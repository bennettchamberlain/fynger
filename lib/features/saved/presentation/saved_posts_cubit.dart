import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum SavedPostsStatus { loading, ready, failure }

class SavedPostsState extends Equatable {
  const SavedPostsState({
    this.status = SavedPostsStatus.loading,
    this.posts = const [],
    this.errorMessage,
  });

  final SavedPostsStatus status;
  final List<SocialPost> posts;
  final String? errorMessage;

  SavedPostsState copyWith({
    SavedPostsStatus? status,
    List<SocialPost>? posts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SavedPostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, posts, errorMessage];
}

class SavedPostsCubit extends Cubit<SavedPostsState> {
  SavedPostsCubit({required SocialRepository repository})
    : _repository = repository,
      super(const SavedPostsState()) {
    _subscription = _repository.watchSavedPosts().listen(
      (posts) => emit(
        state.copyWith(
          status: SavedPostsStatus.ready,
          posts: posts,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: SavedPostsStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<SocialPost>>? _subscription;

  Future<void> toggleSavedPost(String postId) {
    return _repository.toggleSavedPost(postId);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
