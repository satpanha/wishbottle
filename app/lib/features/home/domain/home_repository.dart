import 'home_snapshot.dart';

abstract interface class HomeRepository {
  Future<HomeSnapshot> load();
}
