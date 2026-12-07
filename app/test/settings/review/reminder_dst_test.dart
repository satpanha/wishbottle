import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;
import 'package:wish_bottle/features/settings/data/local_reminder_scheduler.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';

void main() {
  data.initializeTimeZones();
  test('a DST gap never becomes the permanent daily reminder hour', _gap);
  test('fall-back uses one calendar occurrence without adding 24 hours', _overlap);
}

void _gap() {
  final zone = tz.getLocation('America/New_York');
  final now = tz.TZDateTime(zone, 2027, 3, 13, 21);
  final result = nextReminder(now, const ReminderSetting(hour: 2, minute: 30));
  expect(result.hour, 2);
  expect(result.minute, 30);
  expect(result.day, 15);
}

void _overlap() {
  final zone = tz.getLocation('America/New_York');
  final now = tz.TZDateTime(zone, 2027, 11, 6, 21);
  final result = nextReminder(now, const ReminderSetting(hour: 1, minute: 30));
  expect(result.hour, 1);
  expect(result.minute, 30);
  expect(result.day, 7);
  expect(result.isAfter(now), isTrue);
}
