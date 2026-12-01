import 'user.dart';

abstract interface class AuthRepository {
  Future<User?> restoreSession();
  Future<User> login({required String email, required String password});
  Future<User> register({required String email, required String password, required String name});
  Future<void> logout();
}
