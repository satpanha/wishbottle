import '../../../core/storage/token_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/user.dart';
import 'auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.remote, this.storage);
  final AuthRemoteDataSource remote;
  final TokenStorage storage;

  @override
  Future<User?> restoreSession() async {
    if (await storage.read() == null) return null;
    return remote.me();
  }

  @override
  Future<User> login({required String email, required String password}) async =>
      _save(await remote.login(email, password));

  @override
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) async => _save(await remote.register(email, password, name));

  Future<User> _save(AuthSession session) async {
    await storage.write(session.token);
    return session.user;
  }

  @override
  Future<void> logout() => storage.clear();
}
