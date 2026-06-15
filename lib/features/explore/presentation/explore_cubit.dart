import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum ExploreStatus { loading, ready, searching, failure }

class ExploreState extends Equatable {
  const ExploreState({
    this.status = ExploreStatus.loading,
    this.query = '',
    this.posts = const [],
    this.users = const [],
    this.errorMessage,
  });

  final ExploreStatus status;
  final String query;
  final List<SocialPost> posts;
  final List<SocialUser> users;
  final String? errorMessage;

  bool get showingSearchResults => query.trim().isNotEmpty;

  ExploreState copyWith({
    ExploreStatus? status,
    String? query,
    List<SocialPost>? posts,
    List<SocialUser>? users,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExploreState(
      status: status ?? this.status,
      query: query ?? this.query,
      posts: posts ?? this.posts,
      users: users ?? this.users,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, query, posts, users, errorMessage];
}

class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit({required SocialRepository repository})
    : _repository = repository,
      super(const ExploreState()) {
    _postsSubscription = _repository.watchExplorePosts().listen(
      (posts) => emit(
        state.copyWith(
          status: state.showingSearchResults
              ? state.status
              : ExploreStatus.ready,
          posts: posts,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: ExploreStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<SocialPost>>? _postsSubscription;
  StreamSubscription<List<SocialUser>>? _usersSubscription;

  void updateQuery(String query) {
    final normalized = query.trim();
    emit(
      state.copyWith(
        query: query,
        status: normalized.isEmpty
            ? ExploreStatus.ready
            : ExploreStatus.searching,
        users: normalized.isEmpty ? const [] : state.users,
        clearError: true,
      ),
    );

    _usersSubscription?.cancel();
    if (normalized.isEmpty) {
      return;
    }

    _usersSubscription = _repository
        .searchUsers(normalized)
        .listen(
          (users) => emit(
            state.copyWith(
              status: ExploreStatus.ready,
              users: users,
              clearError: true,
            ),
          ),
          onError: (Object error) => emit(
            state.copyWith(
              status: ExploreStatus.failure,
              errorMessage: error.toString(),
            ),
          ),
        );
  }

  @override
  Future<void> close() async {
    await _postsSubscription?.cancel();
    await _usersSubscription?.cancel();
    return super.close();
  }
}
