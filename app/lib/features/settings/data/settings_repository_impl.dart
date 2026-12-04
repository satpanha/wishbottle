import '../domain/reminder_setting.dart';
import '../domain/settings_repository.dart';
import 'settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this.local);
  final SettingsLocalDataSource local;

  @override
  Future<ReminderSetting> load() async {
    final values = await local.read();
    if (values == null || values.length != 3) return const ReminderSetting();
    final hour = int.tryParse(values[1]), minute = int.tryParse(values[2]);
    if (hour == null || minute == null) return const ReminderSetting();
    final setting = ReminderSetting(enabled: values[0] == 'true', hour: hour, minute: minute);
    return setting.validTime ? setting : const ReminderSetting();
  }

  @override
  Future<void> save(ReminderSetting setting) => local.write([
    setting.enabled.toString(),
    setting.hour.toString(),
    setting.minute.toString(),
  ]);
}
