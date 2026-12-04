import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;
import 'package:wish_bottle/features/settings/data/local_reminder_scheduler.dart';
import 'package:wish_bottle/features/settings/domain/constants.dart';
import 'package:wish_bottle/features/settings/domain/reminder_setting.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');
const _zoneChannel = MethodChannel('flutter_timezone');
final _calls = <MethodCall>[];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(_setup);
  tearDown(_cleanup);
  test('one repeating notification uses device timezone, same id, and generic text', _schedule);
  test('iOS initialization does not request permission before enable', _ios);
  test('desktop scheduler is unavailable and never invokes native methods', _desktop);
  test(
    'calendar rollover preserves local reminder time across daylight saving',
    _daylightSaving,
  );
}

void _setup() {
  _calls.clear();
  debugDefaultTargetPlatformOverride = TargetPlatform.android;
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    _calls.add(call);
    return true;
  });
  messenger.setMockMethodCallHandler(_zoneChannel, (_) async => 'Asia/Phnom_Penh');
}

void _cleanup() {
  debugDefaultTargetPlatformOverride = null;
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, null);
  messenger.setMockMethodCallHandler(_zoneChannel, null);
}

Future<void> _schedule() async {
  final scheduler = LocalReminderScheduler(FlutterLocalNotificationsPlugin());
  expect(await scheduler.requestPermission(), isTrue);
  await scheduler.schedule(const ReminderSetting(enabled: true));
  await scheduler.schedule(const ReminderSetting(enabled: true, hour: 9, minute: 15));
  final schedules = _calls.where((call) => call.method == 'zonedSchedule').toList();
  expect(schedules.length, 2);
  for (final call in schedules) {
    final payload = call.arguments as Map<Object?, Object?>;
    expect(payload['id'], reminderNotificationId);
    expect(payload['timeZoneName'], 'Asia/Phnom_Penh');
    expect(payload['matchDateTimeComponents'], DateTimeComponents.time.index);
    expect(payload['title'], reminderTitle);
    expect(payload['body'], reminderBody);
  }
  await scheduler.cancel();
  expect((_calls.last.arguments as Map<Object?, Object?>)['id'], reminderNotificationId);
}

Future<void> _ios() async {
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  IOSFlutterLocalNotificationsPlugin.registerWith();
  final scheduler = LocalReminderScheduler(FlutterLocalNotificationsPlugin());
  await scheduler.schedule(const ReminderSetting(enabled: true));
  final options = _calls.first.arguments as Map<Object?, Object?>;
  expect(options['requestAlertPermission'], isFalse);
  expect(options['requestSoundPermission'], isFalse);
  expect(options['requestBadgePermission'], isFalse);
  expect(_calls.where((call) => call.method == 'requestPermissions'), isEmpty);
  await scheduler.requestPermission();
  expect(_calls.last.method, 'requestPermissions');
}

Future<void> _desktop() async {
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  final scheduler = LocalReminderScheduler(FlutterLocalNotificationsPlugin());
  expect(scheduler.available, isFalse);
  expect(await scheduler.requestPermission(), isFalse);
  await scheduler.schedule(const ReminderSetting());
  await scheduler.cancel();
  expect(_calls, isEmpty);
}

void _daylightSaving() {
  data.initializeTimeZones();
  final zone = tz.getLocation('America/New_York');
  final result = nextReminder(tz.TZDateTime(zone, 2026, 3, 7, 21), const ReminderSetting());
  expect(result.day, 8);
  expect(result.hour, 20);
  expect(result.timeZoneOffset, const Duration(hours: -4));
}
