import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/profile/domain/profile_repository.dart';

import 'fixtures.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.onSignedOut});

  final void Function()? onSignedOut;
  User user = testUser;
  Object? failure;
  Future<User> Function()? loading;
  int loads = 0, logouts = 0;

  @override
  Future<User> load() async {
    loads++;
    if (failure != null) throw failure!;
    return loading == null ? user : loading!();
  }

  @override
  Future<void> logout() async {
    logouts++;
    if (failure != null) throw failure!;
    onSignedOut?.call();
  }
}
