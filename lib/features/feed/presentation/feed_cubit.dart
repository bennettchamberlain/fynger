import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

enum FeedStatus { loading, ready, failure }

class FeedState extends Equatable {
  const FeedState({
    this.status = FeedStatus.loading,
    this.posts = const [],
    this.storyTrays = const [],
    this.currentUser,
    this.pendingUploads = const [],
    this.errorMessage,
  });

  final FeedStatus status;
  final List<SocialPost> posts;
  final List<StoryTray> storyTrays;
  final SocialUser? currentUser;
  final List<PendingPostUpload> pendingUploads;
  final String? errorMessage;

  FeedState copyWith({
    FeedStatus? status,
    List<SocialPost>? posts,
    List<StoryTray>? storyTrays,
    SocialUser? currentUser,
    List<PendingPostUpload>? pendingUploads,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      storyTrays: storyTrays ?? this.storyTrays,
      currentUser: currentUser ?? this.currentUser,
      pendingUploads: pendingUploads ?? this.pendingUploads,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    storyTrays,
    currentUser,
    pendingUploads,
    errorMessage,
  ];
}

class FeedCubit extends Cubit<FeedState> {
  FeedCubit({required SocialRepository repository})
    : _repository = repository,
      super(const FeedState()) {
    _postsSubscription = _repository.watchFeedPosts().listen(
      (posts) => emit(
        state.copyWith(
          status: FeedStatus.ready,
          posts: posts,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );

    _storiesSubscription = _repository.watchStoryTrays().listen(
      (storyTrays) => emit(
        state.copyWith(
          status: FeedStatus.ready,
          storyTrays: storyTrays,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );

    _currentUserSubscription = _repository.watchCurrentUser().listen(
      (currentUser) => emit(
        state.copyWith(
          status: FeedStatus.ready,
          currentUser: currentUser,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<SocialPost>>? _postsSubscription;
  StreamSubscription<List<StoryTray>>? _storiesSubscription;
  StreamSubscription<SocialUser?>? _currentUserSubscription;
  final Map<String, dynamic> _pendingUploadFiles = {};
  static const _uuid = Uuid();

  void queuePostUpload({
    required dynamic imageFile,
    required String caption,
    required String location,
  }) {
    final uploadId = _uuid.v4();
    _pendingUploadFiles[uploadId] = imageFile;

    emit(
      state.copyWith(
        pendingUploads: [
          ...state.pendingUploads,
          PendingPostUpload(
            id: uploadId,
            localPreviewPath: _localPreviewPath(imageFile),
            caption: caption.trim(),
            location: location.trim(),
          ),
        ],
        clearError: true,
      ),
    );

    unawaited(_performPostUpload(uploadId));
  }

  Future<void> retryPostUpload(String uploadId) async {
    final pending = state.pendingUploads
        .where((upload) => upload.id == uploadId)
        .firstOrNull;
    if (pending == null || pending.status != PendingUploadStatus.failed) {
      return;
    }

    emit(
      state.copyWith(
        pendingUploads: state.pendingUploads
            .map(
              (upload) => upload.id == uploadId
                  ? upload.copyWith(
                      status: PendingUploadStatus.uploading,
                      clearError: true,
                    )
                  : upload,
            )
            .toList(growable: false),
      ),
    );

    await _performPostUpload(uploadId);
  }

  void dismissFailedUpload(String uploadId) {
    _pendingUploadFiles.remove(uploadId);
    emit(
      state.copyWith(
        pendingUploads: state.pendingUploads
            .where((upload) => upload.id != uploadId)
            .toList(growable: false),
      ),
    );
  }

  Future<void> _performPostUpload(String uploadId) async {
    final imageFile = _pendingUploadFiles[uploadId];
    final pending = state.pendingUploads
        .where((upload) => upload.id == uploadId)
        .firstOrNull;

    if (imageFile == null || pending == null) {
      return;
    }

    try {
      await _repository.createPost(
        imageFile: imageFile,
        caption: pending.caption,
        location: pending.location,
      );

      _pendingUploadFiles.remove(uploadId);
      if (isClosed) {
        return;
      }

      emit(
        state.copyWith(
          pendingUploads: state.pendingUploads
              .where((upload) => upload.id != uploadId)
              .toList(growable: false),
        ),
      );
    } catch (error) {
      if (isClosed) {
        return;
      }

      emit(
        state.copyWith(
          pendingUploads: state.pendingUploads
              .map(
                (upload) => upload.id == uploadId
                    ? upload.copyWith(
                        status: PendingUploadStatus.failed,
                        errorMessage: error.toString(),
                      )
                    : upload,
              )
              .toList(growable: false),
        ),
      );
    }
  }

  String _localPreviewPath(dynamic imageFile) {
    if (imageFile is File) {
      return imageFile.path;
    }
    if (imageFile is XFile) {
      return imageFile.path;
    }
    return '';
  }

  Future<void> toggleLike(String postId) async {
    final viewerId = _repository.currentUserId;
    if (viewerId == null) {
      return;
    }

    final post = state.posts.firstWhere((item) => item.id == postId);
    final previousPosts = state.posts;
    final updatedPosts = previousPosts
        .map((item) => item.id == postId ? item.toggleLike(viewerId) : item)
        .toList(growable: false);

    emit(state.copyWith(posts: updatedPosts));

    try {
      await _repository.togglePostLike(post);
    } catch (error) {
      emit(
        state.copyWith(
          posts: previousPosts,
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> toggleSavedPost(String postId) async {
    final currentUser = state.currentUser;
    if (currentUser == null) {
      return;
    }

    final previousUser = currentUser;
    final isSaved = currentUser.savedPostIds.contains(postId);
    final savedPostIds = currentUser.savedPostIds.toList();
    if (isSaved) {
      savedPostIds.remove(postId);
    } else {
      savedPostIds.add(postId);
    }

    emit(
      state.copyWith(
        currentUser: currentUser.copyWith(savedPostIds: savedPostIds),
      ),
    );

    try {
      await _repository.toggleSavedPost(postId);
    } catch (error) {
      emit(
        state.copyWith(
          currentUser: previousUser,
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> markStoryViewed({
    required String storyId,
    required String authorId,
  }) {
    return _repository.markStoryViewed(storyId: storyId, authorId: authorId);
  }

  @override
  Future<void> close() async {
    _pendingUploadFiles.clear();
    await _postsSubscription?.cancel();
    await _storiesSubscription?.cancel();
    await _currentUserSubscription?.cancel();
    return super.close();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
