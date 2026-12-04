import 'reminder_setting.dart';

abstract interface class ReminderScheduler {
  bool get available;
  Future<bool> requestPermission();
  Future<void> schedule(ReminderSetting setting);
  Future<void> cancel();
}
