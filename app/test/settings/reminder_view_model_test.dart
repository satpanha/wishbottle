import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';
import '../helpers/fake_reminder_dependencies.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('loads 20:00 without requesting permission, enables and persists', _enable);
  test('denied permission keeps switch off with a clear message', _denied);
  test('time change reschedules one reminder without requesting permission', _time);
  test('logout cancels and persists disabled, even during permission request', _logout);
  test('unsupported platforms do not load storage or call a plugin', _unsupported);
}

Future<ProviderContainer> _container(
  FakeSettingsRepository repo,
  FakeReminderScheduler clock,
) async {
  final c = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      reminderSchedulerProvider.overrideWithValue(clock),
    ],
  );
  addTearDown(c.dispose);
  c.read(reminderStateProvider);
  await settleProviders();
  return c;
}

Future<void> _enable() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler();
  final c = await _container(repo, scheduler);
  expect(c.read(reminderStateProvider).setting.hour, 20);
  expect(scheduler.permissionRequests, 0);
  await c.read(reminderViewModelProvider).setEnabled(true);
  expect(repo.setting.enabled, isTrue);
  expect(scheduler.scheduled.single.hour, 20);
  expect(scheduler.scheduled.single.minute, 0);
}

Future<void> _denied() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler()..permission = false;
  final c = await _container(repo, scheduler);
  await c.read(reminderViewModelProvider).setEnabled(true);
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
  expect(c.read(reminderStateProvider).message, contains('permission'));
  expect(repo.setting.enabled, isFalse);
  expect(scheduler.scheduled, isEmpty);
}

Future<void> _time() async {
  final repo = FakeSettingsRepository()..setting = const ReminderSetting(enabled: true);
  final scheduler = FakeReminderScheduler();
  final c = await _container(repo, scheduler);
  await c.read(reminderViewModelProvider).changeTime(9, 15);
  expect(scheduler.scheduled.last.hour, 9);
  expect(scheduler.scheduled.last.minute, 15);
  expect(repo.setting.minute, 15);
  expect(scheduler.permissionRequests, 0);
}

Future<void> _logout() async {
  final pending = Completer<bool>();
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler()..requesting = () => pending.future;
  final c = await _container(repo, scheduler);
  final enabling = c.read(reminderViewModelProvider).setEnabled(true);
  final logout = c.read(reminderViewModelProvider).logout();
  pending.complete(true);
  await enabling;
  await logout;
  expect(scheduler.cancellations, greaterThan(0));
  expect(repo.setting.enabled, isFalse);
  expect(c.read(reminderStateProvider).setting.enabled, isFalse);
}

Future<void> _unsupported() async {
  final repo = FakeSettingsRepository();
  final scheduler = FakeReminderScheduler()..available = false;
  final c = await _container(repo, scheduler);
  await c.read(reminderViewModelProvider).setEnabled(true);
  await c.read(reminderViewModelProvider).changeTime(8, 0);
  await c.read(reminderViewModelProvider).logout();
  expect(c.read(reminderStateProvider).available, isFalse);
  expect(repo.reads, 0);
  expect(scheduler.permissionRequests, 0);
  expect(scheduler.cancellations, 0);
}
