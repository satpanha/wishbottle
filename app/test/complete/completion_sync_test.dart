import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/complete/domain/reflection_result.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('closing completion reloads server overdue counts', _overdue);
  test('saving the fifth reflection refreshes the cached Profile badge', _reflector);
}

Future<ProviderContainer> _container(
  FakeVisionRepository vision,
  FakeProfileRepository profile,
) async {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
      visionRepositoryProvider.overrideWithValue(vision),
      profileRepositoryProvider.overrideWithValue(profile),
    ],
  );
  addTearDown(container.dispose);
  container.listen(authStateProvider, (_, _) {});
  await settleProviders();
  container.listen(visionStateProvider('vision-1'), (_, _) {});
  container.listen(profileStateProvider, (_, _) {});
  await settleProviders();
  return container;
}

Future<void> _overdue() async {
  final repository = FakeVisionRepository();
  final container = await _container(repository, FakeProfileRepository());
  final vm = container.read(visionViewModelProvider('vision-1'));
  await vm.complete(repository.current.missions.first.tasks.first.activities.first);
  repository.current = Vision.fromJson({...visionJson, 'overdueTaskCount': 0});
  vm.dismissCompletion();
  await settleProviders();
  expect(container.read(visionStateProvider('vision-1')).needsReplan, isFalse);
  expect(repository.loaded, hasLength(2));
}

Future<void> _reflector() async {
  final repository = FakeVisionRepository();
  final profile = FakeProfileRepository();
  repository.reflecting = () async {
    profile.user = User.fromJson({
      ...userJson,
      'xp': 130,
      'badges': [
        badgeJson,
        {...badgeJson, 'code': 'reflector', 'title': 'Reflector'},
      ],
    });
    return const ReflectionResult(id: 'fifth-reflection');
  };
  final container = await _container(repository, profile);
  final vm = container.read(visionViewModelProvider('vision-1'));
  await vm.complete(repository.current.missions.first.tasks.first.activities.first);
  await settleProviders();
  expect(await vm.saveReflection('I kept showing up.'), isTrue);
  await settleProviders();
  final user = container.read(profileStateProvider).requireValue.user;
  expect(user.badges.map((badge) => badge.code), contains('reflector'));
}
