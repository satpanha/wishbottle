import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/complete/domain/complete_result.dart';
import 'package:wish_bottle/features/profile/presentation/profile_state.dart';
import 'package:wish_bottle/features/profile/presentation/profile_view_model.dart';

import '../helpers/fake_profile_repository.dart';
import '../helpers/fixtures.dart';

final provider = AsyncNotifierProvider<ProfileViewModel, ProfileState>(
  () => throw StateError('Override the profile ViewModel in tests.'),
);

void main() {
  test('loads the current user and refreshes through the repository', _load);
  test('initial errors can be retried; refresh failure keeps the current user', _failure);
  test('completion replaces progress immediately and ignores an older refresh', _race);
  test('out-of-order completion responses never lower shared progress', _outOfOrder);
  test('logout delegates to the repository and reports failure safely', _logout);
}

ProviderContainer _container(FakeProfileRepository fake) {
  final container = ProviderContainer(
    overrides: [provider.overrideWith(() => ProfileViewModel(fake))],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _load() async {
  final fake = FakeProfileRepository();
  final container = _container(fake);
  expect((await container.read(provider.future)).user.name, 'Kind');
  fake.user = User.fromJson({...userJson, 'name': 'New name', 'xpIntoLevel': 35});
  await container.read(provider.notifier).refresh();
  expect(container.read(provider).requireValue.user.name, 'New name');
  expect(container.read(provider).requireValue.xpFraction, .35);
  expect(fake.loads, 2);
}

Future<void> _failure() async {
  final fake = FakeProfileRepository()..failure = StateError('private data');
  final container = _container(fake);
  await expectLater(container.read(provider.future), throwsStateError);
  fake.failure = null;
  await container.read(provider.notifier).refresh();
  expect(container.read(provider).requireValue.user.id, 'user-1');
  fake.failure = StateError('private data');
  await container.read(provider.notifier).refresh();
  expect(container.read(provider).requireValue.user.id, 'user-1');
  expect(container.read(provider).requireValue.error, 'Something went wrong. Please try again.');
}

Future<void> _race() async {
  final fake = FakeProfileRepository();
  final container = _container(fake);
  await container.read(provider.future);
  final pending = Completer<User>();
  fake.loading = () => pending.future;
  final vm = container.read(provider.notifier);
  final refreshing = vm.refresh();
  vm.applyCompletion(CompleteResult.fromJson(completionJson));
  expect(container.read(provider).requireValue.user.xp, 130);
  expect(container.read(provider).requireValue.user.xpIntoLevel, 30);
  pending.complete(testUser);
  await refreshing;
  expect(container.read(provider).requireValue.user.xp, 130);
}

Future<void> _logout() async {
  final fake = FakeProfileRepository();
  final container = _container(fake);
  await container.read(provider.future);
  final vm = container.read(provider.notifier);
  fake.failure = StateError('secret');
  await vm.logout();
  expect(container.read(provider).requireValue.error, 'Something went wrong. Please try again.');
  fake.failure = null;
  await vm.logout();
  expect(fake.logouts, 2);
}

Future<void> _outOfOrder() async {
  final fake = FakeProfileRepository();
  final container = _container(fake);
  await container.read(provider.future);
  final pending = Completer<User>();
  fake.loading = () => pending.future;
  final vm = container.read(provider.notifier);
  vm.applyCompletion(
    CompleteResult.fromJson({
      ...completionJson,
      'user': {'xp': 235, 'level': 3, 'leveledUp': true, 'currentStreak': 4, 'longestStreak': 7},
    }),
  );
  vm.applyCompletion(CompleteResult.fromJson(completionJson));
  expect(container.read(provider).requireValue.user.xp, 235);
  expect(container.read(provider).requireValue.user.level, 3);
  pending.complete(User.fromJson({...userJson, 'xp': 235, 'level': 3, 'xpIntoLevel': 35}));
  await container.pump();
}
