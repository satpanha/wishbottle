import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;
import '../domain/constants.dart';
import '../domain/reminder_scheduler.dart';
import '../domain/reminder_setting.dart';

class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler(this.plugin);
  final FlutterLocalNotificationsPlugin plugin;
  Future<void>? _initialization;

  @override
  bool get available =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _initialize() async {
    try {
      await (_initialization ??= _configure());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _configure() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!available) return false;
    await _initialize();
    final android = plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true, badge: false) ?? false;
  }

  @override
  Future<void> schedule(ReminderSetting setting) async {
    if (!available) return;
    await _initialize();
    data.initializeTimeZones();
    final deviceZone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(deviceZone.identifier);
    await plugin.zonedSchedule(
      id: reminderNotificationId,
      title: reminderTitle,
      body: reminderBody,
      scheduledDate: nextReminder(tz.TZDateTime.now(location), setting),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(reminderChannelId, reminderChannelName),
        iOS: DarwinNotificationDetails(presentBadge: false),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    if (!available) return;
    await _initialize();
    await plugin.cancel(id: reminderNotificationId);
  }
}

tz.TZDateTime nextReminder(tz.TZDateTime now, ReminderSetting setting) {
  final today = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    setting.hour,
    setting.minute,
  );
  return today.isAfter(now)
      ? today
      : tz.TZDateTime(
          now.location,
          now.year,
          now.month,
          now.day + 1,
          setting.hour,
          setting.minute,
        );
}
