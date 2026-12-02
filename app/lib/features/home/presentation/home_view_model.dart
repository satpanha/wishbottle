import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/home_repository.dart';
import '../domain/home_snapshot.dart';

class HomeViewModel extends AsyncNotifier<HomeSnapshot> {
  HomeViewModel(this.repository);
  final HomeRepository repository;

  @override
  Future<HomeSnapshot> build() => repository.load();

  Future<void> refresh() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(repository.load);
    if (ref.mounted) state = result;
  }
}
