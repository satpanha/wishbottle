import '../../../core/network/api_client.dart';
import '../../auth/domain/user.dart';

class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this.client);
  final ApiClient client;

  Future<User> load() async => User.fromJson(await client.get('/me'));
}
