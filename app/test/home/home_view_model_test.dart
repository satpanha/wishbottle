import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('home loads progress, bottles and today from the repository', _load);
  test('home supports empty data, error and refresh recovery', _refresh);
}

ProviderContainer _container(FakeHomeRepository fake) {
  final container = ProviderContainer(
    overrides: [
      homeRepositoryProvider.overrideWithValue(fake),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
    ],
  );
  addTearDown(container.dispose);
  final subscription = container.listen(homeStateProvider, (_, _) {});
  addTearDown(subscription.close);
  return container;
}

Future<void> _load() async {
  final fake = FakeHomeRepository();
  final container = _container(fake);
  expect(container.read(homeStateProvider).isLoading, isTrue);
  await settleProviders();
  await container.read(profileViewModelProvider).future;
  await container.pump();
  final home = container.read(homeStateProvider).requireValue;
  expect(home.user.currentStreak, 3);
  expect(home.user.level, 2);
  expect(home.visions.single.bottle.capacity, 1);
  expect(home.today.items.single.activity.title, 'Read');
  expect(fake.loads, 1);
}

Future<void> _refresh() async {
  final fake = FakeHomeRepository()..failure = const ApiException('Try again.');
  final container = _container(fake);
  await settleProviders();
  await container.read(profileViewModelProvider).future;
  await container.pump();
  expect(container.read(homeStateProvider).hasError, isTrue);
  fake.failure = null;
  fake.current = fake.current.copyWith(visions: []);
  await container.read(homeViewModelProvider).refresh();
  expect(container.read(homeStateProvider).requireValue.visions, isEmpty);
  expect(fake.loads, 2);
}
