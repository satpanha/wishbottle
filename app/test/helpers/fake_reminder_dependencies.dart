import 'package:wish_bottle/features/settings/domain/reminder_scheduler.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';
import 'package:wish_bottle/features/settings/domain/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  ReminderSetting setting = const ReminderSetting();
  int reads = 0;
  Object? saveFailure;
  @override
  Future<ReminderSetting> load() async {
    reads++;
    return setting;
  }

  @override
  Future<void> save(ReminderSetting value) async {
    if (saveFailure != null) throw saveFailure!;
    setting = value;
  }
}

class FakeReminderScheduler implements ReminderScheduler {
  @override
  bool available = true;
  bool permission = true;
  int permissionRequests = 0, cancellations = 0;
  final scheduled = <ReminderSetting>[];
  Future<bool> Function()? requesting;
  Future<void> Function()? cancelling, scheduling;
  int permissionChecks = 0;
  @override
  Future<bool> hasPermission() async {
    permissionChecks++;
    return permission;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return requesting == null ? permission : requesting!();
  }

  @override
  Future<void> schedule(ReminderSetting setting) async {
    scheduled.add(setting);
    if (scheduling != null) await scheduling!();
  }

  @override
  Future<void> cancel() async {
    cancellations++;
    if (cancelling != null) await cancelling!();
  }
}
