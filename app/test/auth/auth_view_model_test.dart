import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/auth/presentation/auth_state.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fixtures.dart';

void main() {
  test('restores signed out and signed in sessions', _restore);
  test('login trims email, retains password and signs in', _login);
  test('register forwards name, email and password', _register);
  test('shows API errors and sanitizes unexpected errors', _errors);
  test('prevents duplicate submits and cancels stale completion', _pending);
  test('logout clears session; storage failure retains signed in state', _logout);
}

Future<ProviderContainer> _container(FakeAuthRepository fake) async {
  final container = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(fake)]);
  addTearDown(container.dispose);
  container.read(authStateProvider);
  await Future<void>.delayed(Duration.zero);
  return container;
}

Future<void> _restore() async {
  final empty = await _container(FakeAuthRepository());
  expect(empty.read(authStateProvider).status, AuthStatus.signedOut);
  final saved = await _container(FakeAuthRepository()..restoredUser = testUser);
  expect(saved.read(authStateProvider).user, testUser);
  expect(saved.read(authStateProvider).status, AuthStatus.signedIn);
}

Future<void> _login() async {
  final fake = FakeAuthRepository();
  final container = await _container(fake);
  await container.read(authViewModelProvider).login(' kind@example.com ', ' password ');
  expect(fake.email, 'kind@example.com');
  expect(fake.password, ' password ');
  expect(container.read(authStateProvider).user, testUser);
  expect(container.read(authStateProvider).isLoading, isFalse);
}

Future<void> _register() async {
  final fake = FakeAuthRepository();
  final container = await _container(fake);
  await container.read(authViewModelProvider).register(' kind@example.com ', 'password', ' Kind ');
  expect([fake.email, fake.password, fake.name], ['kind@example.com', 'password', 'Kind']);
  expect(fake.registerCalls, 1);
  expect(container.read(authStateProvider).status, AuthStatus.signedIn);
}

Future<void> _errors() async {
  final fake = FakeAuthRepository()..failure = const ApiException('invalid email or password');
  final container = await _container(fake);
  final vm = container.read(authViewModelProvider);
  await vm.login('kind@example.com', 'incorrect');
  expect(container.read(authStateProvider).error, 'invalid email or password');
  fake.failure = StateError('private details');
  await vm.login('kind@example.com', 'incorrect');
  expect(container.read(authStateProvider).error, 'Something went wrong. Please try again.');
  expect(container.read(authStateProvider).isLoading, isFalse);
}

Future<void> _pending() async {
  final completer = Completer<User>();
  final fake = FakeAuthRepository()..authenticate = () => completer.future;
  final container = await _container(fake);
  final vm = container.read(authViewModelProvider);
  final pending = vm.login('kind@example.com', 'password');
  expect(container.read(authStateProvider).isLoading, isTrue);
  await vm.login('kind@example.com', 'password');
  expect(fake.loginCalls, 1);
  vm.sessionExpired();
  completer.complete(testUser);
  await pending;
  expect(container.read(authStateProvider).status, AuthStatus.signedOut);
}

Future<void> _logout() async {
  final fake = FakeAuthRepository()..restoredUser = testUser;
  final container = await _container(fake);
  final vm = container.read(authViewModelProvider);
  fake.failure = StateError('storage');
  await vm.logout();
  expect(container.read(authStateProvider).status, AuthStatus.signedIn);
  expect(container.read(authStateProvider).error, contains('Unable to sign out'));
  fake.failure = null;
  await vm.logout();
  expect(fake.logoutCalls, 2);
  expect(container.read(authStateProvider).user, isNull);
  expect(container.read(authStateProvider).status, AuthStatus.signedOut);
}
