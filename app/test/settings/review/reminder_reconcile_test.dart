import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';
import '../../helpers/fake_reminder_dependencies.dart';
import '../../helpers/reminder_test_container.dart';

void main() {
  test('permission revoked later disables and cancels without another prompt', _revoked);
  test('resume refreshes an enabled reminder in the current timezone using one id', _resume);
  test('permission restored externally does not enable a disabled reminder', _restored);
}

Future<void> _revoked() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.setEnabled(true);
  scheduler.permission = false;
  await vm.reconcile();
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  expect(c.read(reminderStateProvider).message, contains('permission'));
  expect(repo.setting.enabled, isFalse);
  expect(scheduler.cancellations, greaterThan(0));
  expect(scheduler.permissionRequests, 1);
}

Future<void> _resume() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.setEnabled(true);
  final count = scheduler.scheduled.length;
  await vm.reconcile();
  expect(scheduler.scheduled.length, count + 1);
  expect(scheduler.scheduled.last.hour, 20);
  expect(scheduler.permissionRequests, 1);
}

Future<void> _restored() async {
  final repo = FakeSettingsRepository()..setting = const ReminderSetting(hour: 9);
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  await c.read(reminderViewModelProvider).reconcile();
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  expect(scheduler.scheduled, isEmpty);
  expect(scheduler.permissionRequests, 0);
}
