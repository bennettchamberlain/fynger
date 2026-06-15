import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum ReelsStatus { loading, ready, failure }

class ReelsState extends Equatable {
  const ReelsState({
    this.status = ReelsStatus.loading,
    this.reels = const [],
    this.errorMessage,
  });

  final ReelsStatus status;
  final List<SocialReel> reels;
  final String? errorMessage;

  ReelsState copyWith({
    ReelsStatus? status,
    List<SocialReel>? reels,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReelsState(
      status: status ?? this.status,
      reels: reels ?? this.reels,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, reels, errorMessage];
}

class ReelsCubit extends Cubit<ReelsState> {
  ReelsCubit({required SocialRepository repository})
    : _repository = repository,
      super(const ReelsState()) {
    _subscription = _repository.watchReels().listen(
      (reels) => emit(
        state.copyWith(
          status: ReelsStatus.ready,
          reels: reels,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: ReelsStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<SocialReel>>? _subscription;

  Future<void> toggleLike(String reelId) async {
    final viewerId = _repository.currentUserId;
    if (viewerId == null) {
      return;
    }

    final reel = state.reels.firstWhere((item) => item.id == reelId);
    final previousReels = state.reels;
    final updatedReels = previousReels
        .map((item) => item.id == reelId ? item.toggleLike(viewerId) : item)
        .toList(growable: false);

    emit(state.copyWith(reels: updatedReels));

    try {
      await _repository.toggleReelLike(reel);
    } catch (error) {
      emit(
        state.copyWith(
          reels: previousReels,
          status: ReelsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
