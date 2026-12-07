import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'fake_reminder_dependencies.dart';
import 'vision_test_container.dart';
import 'fake_auth_repository.dart';

Future<ProviderContainer> reminderContainer(
  FakeSettingsRepository repo,
  FakeReminderScheduler scheduler, {
  FakeAuthRepository? auth,
}) async {
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      if (auth != null) authRepositoryProvider.overrideWithValue(auth),
    ],
  );
  addTearDown(container.dispose);
  container.read(reminderStateProvider);
  if (auth != null) container.read(authStateProvider);
  await settleProviders();
  return container;
}
