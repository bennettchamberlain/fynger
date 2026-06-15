import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/shared/data/social_repository.dart';

enum StoryComposerStatus { idle, submitting, success, failure }

class StoryComposerState extends Equatable {
  const StoryComposerState({
    this.status = StoryComposerStatus.idle,
    this.errorMessage,
  });

  final StoryComposerStatus status;
  final String? errorMessage;

  StoryComposerState copyWith({
    StoryComposerStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StoryComposerState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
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
      await _repository.createStory(imageFile: imageFile, caption: caption);
      emit(
        state.copyWith(status: StoryComposerStatus.success, clearError: true),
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
