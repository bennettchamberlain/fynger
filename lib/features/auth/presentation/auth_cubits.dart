import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynger/features/auth/data/auth_repository.dart';

enum SessionAuthStatus { checking, authenticated, unauthenticated }

class SessionAuthState extends Equatable {
  const SessionAuthState({required this.status, this.userId});

  const SessionAuthState.checking() : this(status: SessionAuthStatus.checking);

  final SessionAuthStatus status;
  final String? userId;

  @override
  List<Object?> get props => [status, userId];
}

class SessionAuthCubit extends Cubit<SessionAuthState> {
  SessionAuthCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const SessionAuthState.checking()) {
    final currentUser = _authRepository.currentUser;
    emit(
      currentUser == null
          ? const SessionAuthState(status: SessionAuthStatus.unauthenticated)
          : SessionAuthState(
              status: SessionAuthStatus.authenticated,
              userId: currentUser.uid,
            ),
    );
    _subscription = _authRepository.authStateChanges().listen((user) {
      emit(
        user == null
            ? const SessionAuthState(status: SessionAuthStatus.unauthenticated)
            : SessionAuthState(
                status: SessionAuthStatus.authenticated,
                userId: user.uid,
              ),
      );
    });
  }

  final AuthRepository _authRepository;
  StreamSubscription<dynamic>? _subscription;

  Future<void> signOut() => _authRepository.signOut();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

enum AuthMode { signIn, signUp }

enum AuthSubmissionStatus { idle, submitting, failure }

class AuthFormState extends Equatable {
  const AuthFormState({
    this.mode = AuthMode.signIn,
    this.status = AuthSubmissionStatus.idle,
    this.errorMessage,
  });

  final AuthMode mode;
  final AuthSubmissionStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == AuthSubmissionStatus.submitting;

  AuthFormState copyWith({
    AuthMode? mode,
    AuthSubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthFormState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [mode, status, errorMessage];
}

class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthFormState());

  final AuthRepository _authRepository;

  void toggleMode() {
    emit(
      AuthFormState(
        mode: state.mode == AuthMode.signIn ? AuthMode.signUp : AuthMode.signIn,
      ),
    );
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> submitSignIn({
    required String email,
    required String password,
  }) async {
    emit(
      state.copyWith(status: AuthSubmissionStatus.submitting, clearError: true),
    );

    try {
      await _authRepository.signIn(email: email, password: password);
      emit(state.copyWith(status: AuthSubmissionStatus.idle, clearError: true));
    } catch (error) {
      emit(
        state.copyWith(
          status: AuthSubmissionStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> submitSignUp({
    required String email,
    required String password,
    required String confirmPassword,
    required String username,
    required String bio,
    required dynamic profile,
  }) async {
    emit(
      state.copyWith(status: AuthSubmissionStatus.submitting, clearError: true),
    );

    try {
      await _authRepository.signUp(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        username: username,
        bio: bio,
        profile: profile,
      );
      emit(state.copyWith(status: AuthSubmissionStatus.idle, clearError: true));
    } catch (error) {
      emit(
        state.copyWith(
          status: AuthSubmissionStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
