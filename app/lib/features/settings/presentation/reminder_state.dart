import '../domain/reminder_setting.dart';

class ReminderState {
  const ReminderState({
    this.setting = const ReminderSetting(),
    this.available = true,
    this.busy = false,
    this.message,
  });
  final ReminderSetting setting;
  final bool available, busy;
  final String? message;

  ReminderState copyWith({ReminderSetting? setting, bool? busy, String? message}) =>
      ReminderState(
        setting: setting ?? this.setting,
        available: available,
        busy: busy ?? this.busy,
        message: message,
      );
}
