import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/user.dart';
import 'dart:async';

class ReminderAuthRepository implements AuthRepository {
  const ReminderAuthRepository(this.auth, this.cancelReminder);
  final AuthRepository auth;
  final Future<void> Function() cancelReminder;

  @override
  Future<User?> restoreSession() => auth.restoreSession();
  @override
  Future<User> login({required String email, required String password}) =>
      auth.login(email: email, password: password);
  @override
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) => auth.register(email: email, password: password, name: name);
  @override
  Future<void> logout() async {
    try {
      await auth.logout();
    } finally {
      _cleanup();
    }
  }

  void _cleanup() {
    try {
      unawaited(cancelReminder().catchError((Object _) {}));
    } catch (_) {
      return;
    }
  }
}
