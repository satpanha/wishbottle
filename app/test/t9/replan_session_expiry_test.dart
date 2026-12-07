import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/auth/presentation/auth_state.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_reminder_dependencies.dart';
import '../helpers/fixtures.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('replan 401 clears token, expires auth and cancels the reminder', _unauthorized);
}

ProviderContainer _container(FakeReminderScheduler scheduler, MemoryTokenStorage storage) {
  final c = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
      tokenStorageProvider.overrideWithValue(storage),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    ],
  );
  addTearDown(c.dispose);
  c.read(dioProvider).httpClientAdapter = StubAdapter(
    (request) => request.path.endsWith('/replan')
        ? jsonResponse({
            'error': {'code': 'UNAUTHORIZED', 'message': 'Unauthorized'},
          }, status: 401)
        : jsonResponse(visionJson),
  );
  return c;
}

Future<void> _unauthorized() async {
  final scheduler = FakeReminderScheduler();
  final storage = MemoryTokenStorage()..token = 'expired';
  final c = _container(scheduler, storage);
  c.listen(authStateProvider, (_, _) {});
  await settleProviders();
  await c.read(reminderViewModelProvider).setEnabled(true);
  final cancellations = scheduler.cancellations;
  await _loadVision(c);
  expect(c.read(visionStateProvider('vision-1')).isLoading, isFalse);
  expect(c.read(visionStateProvider('vision-1')).needsReplan, isTrue);
  expect(c.read(authStateProvider).status, AuthStatus.signedIn);
  await c.read(visionViewModelProvider('vision-1')).replan();
  await settleProviders();
  expect(storage.token, isNull);
  expect(c.read(authStateProvider).status, AuthStatus.signedOut);
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  expect(scheduler.cancellations, greaterThan(cancellations));
}

Future<void> _loadVision(ProviderContainer container) async {
  final ready = Completer<void>();
  final subscription = container.listen(visionStateProvider('vision-1'), (_, state) {
    if (!state.isLoading && !ready.isCompleted) ready.complete();
  });
  addTearDown(subscription.close);
  await ready.future;
}
