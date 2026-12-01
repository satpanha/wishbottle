import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';
import 'auth_state.dart';

class AuthViewModel extends Notifier<AuthState> {
  AuthViewModel(this.repository);
  final AuthRepository repository;
  int _operation = 0;

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState();
  }

  Future<void> _restore() async {
    if (ref.mounted) await _run(repository.restoreSession);
  }

  Future<void> login(String email, String password) =>
      _authenticate(() => repository.login(email: email.trim(), password: password));

  Future<void> register(String email, String password, String name) => _authenticate(
    () => repository.register(email: email.trim(), password: password, name: name.trim()),
  );

  Future<void> _authenticate(Future<User> Function() action) async {
    if (state.isLoading || state.status == AuthStatus.restoring) return;
    await _run(action);
  }

  Future<void> _run(Future<User?> Function() action) async {
    final operation = ++_operation;
    state = state.copyWith(isLoading: true);
    try {
      final user = await action();
      if (!ref.mounted || operation != _operation) return;
      state = AuthState(
        user: user,
        status: user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
      );
    } catch (error) {
      if (!ref.mounted || operation != _operation) return;
      state = AuthState(status: AuthStatus.signedOut, error: _message(error));
    }
  }

  Future<void> logout() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      await repository.logout();
      if (ref.mounted) sessionExpired();
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isLoading: false, error: 'Unable to sign out. Please try again.');
      }
    }
  }

  void sessionExpired() {
    _operation++;
    state = const AuthState(status: AuthStatus.signedOut);
  }

  String _message(Object error) =>
      error is ApiException ? error.message : 'Something went wrong. Please try again.';
}
