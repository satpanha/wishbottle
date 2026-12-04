import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/settings/data/settings_local_data_source.dart';
import 'package:wish_bottle/features/settings/data/settings_repository_impl.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';

class MemorySettingsSource extends SettingsLocalDataSource {
  MemorySettingsSource() : super(SharedPreferencesAsync.new);
  List<String>? stored;
  @override
  Future<List<String>?> read() async => stored;
  @override
  Future<void> write(List<String> value) async {
    stored = value;
  }
}

void main() {
  test('missing setting defaults to off at 20:00 and chosen time survives reload', _roundTrip);
  test('corrupt saved times fall back safely to default', _corrupt);
}

Future<void> _roundTrip() async {
  final source = MemorySettingsSource();
  final repo = SettingsRepositoryImpl(source);
  expect((await repo.load()).enabled, isFalse);
  expect((await repo.load()).hour, 20);
  await repo.save(const ReminderSetting(enabled: true, hour: 7, minute: 45));
  final restored = await SettingsRepositoryImpl(source).load();
  expect(restored.enabled, isTrue);
  expect(restored.hour, 7);
  expect(restored.minute, 45);
}

Future<void> _corrupt() async {
  final source = MemorySettingsSource()..stored = ['true', '99', '-4'];
  final restored = await SettingsRepositoryImpl(source).load();
  expect(restored.enabled, isFalse);
  expect(restored.hour, 20);
}
