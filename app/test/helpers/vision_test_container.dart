import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';

import 'fake_auth_repository.dart';
import 'fake_vision_repository.dart';
import 'fake_profile_repository.dart';
import 'fixtures.dart';

Future<ProviderContainer> visionContainer(FakeVisionRepository fake) async {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
      visionRepositoryProvider.overrideWithValue(fake),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
    ],
  );
  addTearDown(container.dispose);
  container.read(authStateProvider);
  await settleProviders();
  return container;
}

Future<void> settleProviders() => Future<void>.delayed(Duration.zero);
