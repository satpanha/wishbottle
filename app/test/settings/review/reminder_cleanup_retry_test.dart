import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import '../../helpers/fake_reminder_dependencies.dart';
import '../../helpers/reminder_test_container.dart';

void main() {
  test('failed native cancellation still disables storage and is retried', _nativeFailure);
  test('failed persistence cannot transfer enabled state to the next account', _storageFailure);
}

Future<void> _nativeFailure() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.setEnabled(true);
  scheduler.cancelling = () async => throw StateError('native failure');
  await vm.logout();
  expect(repo.setting.enabled, isFalse);
  expect(c.read(reminderStateProvider).message, isNotNull);
  scheduler.cancelling = null;
  await vm.reconcile();
  expect(c.read(reminderStateProvider).message, isNull);
  expect(scheduler.cancellations, 2);
}

Future<void> _storageFailure() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.sessionChanged('user-a');
  await vm.setEnabled(true);
  repo.saveFailure = StateError('storage failure');
  await vm.logout();
  await vm.sessionChanged('user-b');
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  repo.saveFailure = null;
  await vm.reconcile();
  expect(repo.setting.enabled, isFalse);
  expect(repo.setting.ownerId, 'user-b');
}
