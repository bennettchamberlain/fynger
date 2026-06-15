import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum ProfileStatus { loading, ready, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.user,
    this.posts = const [],
    this.errorMessage,
  });

  final ProfileStatus status;
  final SocialUser? user;
  final List<SocialPost> posts;
  final String? errorMessage;

  bool get hasUser => user != null;

  ProfileState copyWith({
    ProfileStatus? status,
    SocialUser? user,
    List<SocialPost>? posts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      posts: posts ?? this.posts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, posts, errorMessage];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required SocialRepository repository, this.userId})
    : _repository = repository,
      super(const ProfileState()) {
    _start();
  }

  final SocialRepository _repository;
  final String? userId;
  StreamSubscription<SocialUser?>? _userSubscription;
  StreamSubscription<List<SocialPost>>? _postsSubscription;

  bool get isCurrentUser => state.user?.id == _repository.currentUserId;

  void _start() {
    final resolvedUserId = userId ?? _repository.currentUserId;
    if (resolvedUserId == null) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'No profile is available for this session.',
        ),
      );
      return;
    }

    _userSubscription = _repository
        .watchUser(resolvedUserId)
        .listen(
          (user) => emit(
            state.copyWith(
              status: user == null
                  ? ProfileStatus.failure
                  : ProfileStatus.ready,
              user: user,
              errorMessage: user == null ? 'Profile not found.' : null,
              clearError: user != null,
            ),
          ),
          onError: (Object error) => emit(
            state.copyWith(
              status: ProfileStatus.failure,
              errorMessage: error.toString(),
            ),
          ),
        );

    _postsSubscription = _repository
        .watchPostsByUser(resolvedUserId)
        .listen(
          (posts) => emit(
            state.copyWith(
              status: ProfileStatus.ready,
              posts: posts,
              clearError: true,
            ),
          ),
          onError: (Object error) => emit(
            state.copyWith(
              status: ProfileStatus.failure,
              errorMessage: error.toString(),
            ),
          ),
        );
  }

  Future<void> toggleFollow() async {
    final user = state.user;
    if (user == null || isCurrentUser) {
      return;
    }

    try {
      await _repository.toggleFollow(user.id);
    } catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _userSubscription?.cancel();
    await _postsSubscription?.cancel();
    return super.close();
  }
}
