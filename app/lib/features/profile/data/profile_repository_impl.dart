import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/user.dart';
import '../domain/profile_repository.dart';
import 'profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this.remote, this.auth, this.onSignedOut);
  final ProfileRemoteDataSource remote;
  final AuthRepository auth;
  final void Function() onSignedOut;

  @override
  Future<User> load() => remote.load();

  @override
  Future<void> logout() async {
    await auth.logout();
    onSignedOut();
  }
}
