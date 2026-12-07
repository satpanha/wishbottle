import '../domain/reminder_scheduler.dart';
import '../domain/reminder_setting.dart';
import '../domain/settings_repository.dart';

class ReminderOperations {
  Future<void> _tail = Future.value();

  Future<void> run(Future<void> Function() action) {
    final next = _tail.then((_) => action());
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}

Future<void> clearReminder(
  SettingsRepository repository,
  ReminderScheduler scheduler,
  ReminderSetting setting,
) async {
  Object? failure;
  try {
    await scheduler.cancel();
  } catch (error) {
    failure = error;
  }
  try {
    await repository.save(setting);
  } catch (error) {
    failure ??= error;
  }
  if (failure != null) throw failure;
}
