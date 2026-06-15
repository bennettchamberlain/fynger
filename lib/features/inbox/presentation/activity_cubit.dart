import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum ActivityStatus { loading, ready, failure }

class ActivityState extends Equatable {
  const ActivityState({
    this.status = ActivityStatus.loading,
    this.entries = const [],
    this.errorMessage,
  });

  final ActivityStatus status;
  final List<ActivityEntry> entries;
  final String? errorMessage;

  ActivityState copyWith({
    ActivityStatus? status,
    List<ActivityEntry>? entries,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ActivityState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, entries, errorMessage];
}

class ActivityCubit extends Cubit<ActivityState> {
  ActivityCubit({required SocialRepository repository})
    : _repository = repository,
      super(const ActivityState()) {
    _subscription = _repository.watchActivity().listen(
      (entries) => emit(
        state.copyWith(
          status: ActivityStatus.ready,
          entries: entries,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: ActivityStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<ActivityEntry>>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
