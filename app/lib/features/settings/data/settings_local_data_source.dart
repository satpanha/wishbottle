import 'package:shared_preferences/shared_preferences.dart';
import '../domain/constants.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(this.preferences);
  final SharedPreferencesAsync Function() preferences;

  Future<List<String>?> read() => preferences().getStringList(reminderStorageKey);
  Future<void> write(List<String> value) =>
      preferences().setStringList(reminderStorageKey, value);
}
