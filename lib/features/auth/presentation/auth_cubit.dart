import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

enum AuthStatus { unauthenticated, loading, authenticated, failure }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.user,
    this.message,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? message;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? message,
    bool clearMessage = false,
  }) => AuthState(
    status: status ?? this.status,
    user: user ?? this.user,
    message: clearMessage ? null : message ?? this.message,
  );
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState()) {
    _subscription = _repository.authStateChanges().listen(
      (user) => emit(
        AuthState(
          status: user == null
              ? AuthStatus.unauthenticated
              : AuthStatus.authenticated,
          user: user,
        ),
      ),
      onError: (Object error) =>
          emit(AuthState(status: AuthStatus.failure, message: _message(error))),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _subscription;

  Future<bool> submit({
    required String email,
    required String password,
    required bool signUp,
  }) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      final user = signUp
          ? await _repository.signUp(email: email, password: password)
          : await _repository.signIn(email: email, password: password);
      emit(AuthState(status: AuthStatus.authenticated, user: user));
      return true;
    } catch (error) {
      emit(AuthState(status: AuthStatus.failure, message: _message(error)));
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _repository.sendPasswordResetEmail(email);
      return true;
    } catch (error) {
      emit(AuthState(status: AuthStatus.failure, message: _message(error)));
      return false;
    }
  }

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}

String _message(Object error) {
  final text = error.toString();
  if (text.contains('operation-not-allowed')) {
    return 'Email/password sign-in has not been enabled.';
  }
  if (text.contains('invalid-credential') || text.contains('wrong-password')) {
    return 'Email or password is incorrect.';
  }
  if (text.contains('email-already-in-use')) {
    return 'This email is already registered.';
  }
  if (text.contains('weak-password')) {
    return 'Choose a stronger password.';
  }
  return 'Unable to authenticate. Please try again.';
}
