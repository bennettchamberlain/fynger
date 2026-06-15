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
    this.storyUsers = const [],
    this.errorMessage,
  });

  final FeedStatus status;
  final List<SocialPost> posts;
  final List<SocialUser> storyUsers;
  final String? errorMessage;

  FeedState copyWith({
    FeedStatus? status,
    List<SocialPost>? posts,
    List<SocialUser>? storyUsers,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      storyUsers: storyUsers ?? this.storyUsers,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, posts, storyUsers, errorMessage];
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

    _storiesSubscription = _repository.watchStoryUsers().listen(
      (storyUsers) => emit(
        state.copyWith(
          status: FeedStatus.ready,
          storyUsers: storyUsers,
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
  StreamSubscription<List<SocialUser>>? _storiesSubscription;

  Future<void> toggleLike(String postId) async {
    final viewerId = _repository.currentUserId;
    if (viewerId == null) {
      return;
    }

    final post = state.posts.firstWhere((item) => item.id == postId);
    final updatedPosts = state.posts
        .map((item) => item.id == postId ? item.toggleLike(viewerId) : item)
        .toList(growable: false);

    emit(state.copyWith(posts: updatedPosts));

    try {
      await _repository.togglePostLike(post);
    } catch (error) {
      emit(
        state.copyWith(
          posts: state.posts,
          status: FeedStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _postsSubscription?.cancel();
    await _storiesSubscription?.cancel();
    return super.close();
  }
}
