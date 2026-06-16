import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

enum StoryComposerStatus { idle, submitting, success, failure }

class StoryComposerState extends Equatable {
  const StoryComposerState({
    this.status = StoryComposerStatus.idle,
    this.createdTray,
    this.errorMessage,
  });

  final StoryComposerStatus status;
  final StoryTray? createdTray;
  final String? errorMessage;

  StoryComposerState copyWith({
    StoryComposerStatus? status,
    StoryTray? createdTray,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StoryComposerState(
      status: status ?? this.status,
      createdTray: createdTray ?? this.createdTray,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, createdTray, errorMessage];
}

class StoryComposerCubit extends Cubit<StoryComposerState> {
  StoryComposerCubit({required SocialRepository repository})
    : _repository = repository,
      super(const StoryComposerState());

  final SocialRepository _repository;

  Future<void> submitStory({
    required dynamic imageFile,
    required String caption,
  }) async {
    emit(
      state.copyWith(status: StoryComposerStatus.submitting, clearError: true),
    );

    try {
      final createdTray = await _repository.createStory(
        imageFile: imageFile,
        caption: caption,
      );
      emit(
        state.copyWith(
          status: StoryComposerStatus.success,
          createdTray: createdTray,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: StoryComposerStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
