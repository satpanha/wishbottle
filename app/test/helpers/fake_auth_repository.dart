import 'package:wish_bottle/features/auth/domain/auth_repository.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';

import 'fixtures.dart';

class FakeAuthRepository implements AuthRepository {
  User? restoredUser;
  Object? failure;
  Future<User> Function()? authenticate;
  String? email, password, name;
  int loginCalls = 0, registerCalls = 0, logoutCalls = 0;

  @override
  Future<User?> restoreSession() async => restoredUser;

  @override
  Future<User> login({required String email, required String password}) async {
    loginCalls++;
    this.email = email;
    this.password = password;
    return _result();
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) async {
    registerCalls++;
    this.email = email;
    this.password = password;
    this.name = name;
    return _result();
  }

  Future<User> _result() async {
    if (failure != null) throw failure!;
    return authenticate == null ? testUser : authenticate!();
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    if (failure != null) throw failure!;
  }
}
