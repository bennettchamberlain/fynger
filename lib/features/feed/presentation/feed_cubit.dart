import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum FeedStatus { loading, ready, failure }

class FeedState extends Equatable {
  const FeedState({
    this.status = FeedStatus.loading,
    this.posts = const [],
    this.storyTrays = const [],
    this.currentUser,
    this.errorMessage,
  });

  final FeedStatus status;
  final List<SocialPost> posts;
  final List<StoryTray> storyTrays;
  final SocialUser? currentUser;
  final String? errorMessage;

  FeedState copyWith({
    FeedStatus? status,
    List<SocialPost>? posts,
    List<StoryTray>? storyTrays,
    SocialUser? currentUser,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      storyTrays: storyTrays ?? this.storyTrays,
      currentUser: currentUser ?? this.currentUser,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    storyTrays,
    currentUser,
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
    await _postsSubscription?.cancel();
    await _storiesSubscription?.cancel();
    await _currentUserSubscription?.cancel();
    return super.close();
  }
}
