import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import '../../helpers/fake_reminder_dependencies.dart';
import '../../helpers/reminder_test_container.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/vision_test_container.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';

void main() {
  test(
    'session exit invalidates an unfinished permission request immediately',
    _latePermission,
  );
  test('a second account starts off at 20:00', _nextUser);
  test('auth expiry resets reminders before another account signs in', _expired);
  test('the same account restores its saved reminder without another prompt', _restoreOwner);
}

Future<void> _expired() async {
  final auth = FakeAuthRepository()..restoredUser = testUser;
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler, auth: auth);
  await c.read(reminderViewModelProvider).changeTime(8, 45);
  await c.read(reminderViewModelProvider).setEnabled(true);
  c.read(authViewModelProvider).sessionExpired();
  await settleProviders();
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  auth.authenticate = () async => User.fromJson({...userJson, 'id': 'user-b'});
  await c.read(authViewModelProvider).login('another@example.com', 'password');
  await settleProviders();
  expect(c.read(reminderStateProvider).setting.hour, 20);
  expect(c.read(reminderStateProvider).setting.ownerId, 'user-b');
  expect(repo.setting.enabled, isFalse);
}

Future<void> _restoreOwner() async {
  final repo = FakeSettingsRepository()
    ..setting = const ReminderSetting(enabled: true, hour: 9, ownerId: 'user-a');
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  await c.read(reminderViewModelProvider).sessionChanged('user-a');
  expect(c.read(reminderStateProvider).setting.enabled, isTrue);
  expect(scheduler.scheduled.last.hour, 9);
  expect(scheduler.permissionRequests, 0);
}

Future<void> _latePermission() async {
  final pending = Completer<bool>();
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler()..requesting = () => pending.future;
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.sessionChanged('user-a');
  final enabling = vm.setEnabled(true);
  await vm.sessionChanged(null);
  await vm.sessionChanged('user-b');
  pending.complete(true);
  await enabling;
  expect(scheduler.scheduled, isEmpty);
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
}

Future<void> _nextUser() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await reminderContainer(repo, scheduler);
  final vm = c.read(reminderViewModelProvider);
  await vm.sessionChanged('user-a');
  await vm.changeTime(9, 15);
  await vm.setEnabled(true);
  await vm.sessionChanged('user-b');
  final setting = c.read(reminderStateProvider).setting;
  expect(setting.enabled, isFalse);
  expect(setting.hour, 20);
  expect(setting.minute, 0);
  expect(repo.setting.enabled, isFalse);
  expect(scheduler.cancellations, greaterThan(0));
}
