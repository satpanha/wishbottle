import '../domain/home_repository.dart';
import '../domain/home_snapshot.dart';
import 'home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this.remote);
  final HomeRemoteDataSource remote;

  @override
  Future<HomeSnapshot> load() async {
    final (user, visions, today) = await (remote.me(), remote.visions(), remote.today()).wait;
    return HomeSnapshot(user: user, visions: visions, today: today);
  }
}
