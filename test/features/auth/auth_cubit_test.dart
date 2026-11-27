import 'dart:async';

import 'package:ai_food_calo_flutter/features/auth/domain/auth_repository.dart';
import 'package:ai_food_calo_flutter/features/auth/domain/auth_user.dart';
import 'package:ai_food_calo_flutter/features/auth/presentation/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('auth cubit emits authenticated after successful sign in', () async {
    final repository = _FakeAuthRepository();
    final cubit = AuthCubit(repository);

    final result = await cubit.submit(
      email: 'user@example.com',
      password: 'password',
      signUp: false,
    );

    expect(result, isTrue);
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user?.email, 'user@example.com');
    await cubit.close();
  });

  test('auth cubit exposes a usable failure message', () async {
    final cubit = AuthCubit(_FakeAuthRepository(failSignIn: true));

    final result = await cubit.submit(
      email: 'user@example.com',
      password: 'password',
      signUp: false,
    );

    expect(result, isFalse);
    expect(cubit.state.status, AuthStatus.failure);
    expect(cubit.state.message, 'Email or password is incorrect.');
    await cubit.close();
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.failSignIn = false});

  final bool failSignIn;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (failSignIn) throw Exception('invalid-credential');
    return AuthUser(id: 'uid', email: email);
  }

  @override
  Future<AuthUser> signUp({required String email, required String password}) =>
      signIn(email: email, password: password);

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signOut() async => _controller.add(null);
}
