import '../../../core/network/api_client.dart';
import '../domain/auth_session.dart';
import '../domain/user.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this.client);
  final ApiClient client;

  Future<AuthSession> login(String email, String password) async => AuthSession.fromJson(
    await client.post('/auth/login', {'email': email, 'password': password}),
  );

  Future<AuthSession> register(String email, String password, String name) async =>
      AuthSession.fromJson(
        await client.post('/auth/register', {'email': email, 'password': password, 'name': name}),
      );

  Future<User> me() async => User.fromJson(await client.get('/me'));
}
