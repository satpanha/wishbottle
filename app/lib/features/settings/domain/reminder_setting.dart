import 'constants.dart';

class ReminderSetting {
  const ReminderSetting({
    this.enabled = false,
    this.hour = defaultReminderHour,
    this.minute = defaultReminderMinute,
    this.ownerId,
  });
  final bool enabled;
  final int hour, minute;
  final String? ownerId;

  ReminderSetting copyWith({bool? enabled, int? hour, int? minute, String? ownerId}) =>
      ReminderSetting(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        ownerId: ownerId ?? this.ownerId,
      );

  bool get validTime =>
      hour >= 0 && hour < hoursPerDay && minute >= 0 && minute < minutesPerHour;
}
