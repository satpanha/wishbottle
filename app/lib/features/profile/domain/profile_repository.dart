import '../../auth/domain/user.dart';

abstract interface class ProfileRepository {
  Future<User> load();
  Future<void> logout();
}
