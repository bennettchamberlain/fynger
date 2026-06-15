import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum InboxStatus { loading, ready, failure }

class InboxState extends Equatable {
  const InboxState({
    this.status = InboxStatus.loading,
    this.entries = const [],
    this.errorMessage,
  });

  final InboxStatus status;
  final List<InboxEntry> entries;
  final String? errorMessage;

  InboxState copyWith({
    InboxStatus? status,
    List<InboxEntry>? entries,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InboxState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, entries, errorMessage];
}

class InboxCubit extends Cubit<InboxState> {
  InboxCubit({required SocialRepository repository})
    : _repository = repository,
      super(const InboxState()) {
    _subscription = _repository.watchInbox().listen(
      (entries) => emit(
        state.copyWith(
          status: InboxStatus.ready,
          entries: entries,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: InboxStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  final SocialRepository _repository;
  StreamSubscription<List<InboxEntry>>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
