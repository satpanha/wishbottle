import 'reminder_setting.dart';

abstract interface class SettingsRepository {
  Future<ReminderSetting> load();
  Future<void> save(ReminderSetting setting);
}
