import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/constants.dart';
import '../domain/reminder_scheduler.dart';
import '../domain/reminder_setting.dart';
import '../domain/settings_repository.dart';
import 'reminder_state.dart';

class ReminderViewModel extends Notifier<ReminderState> {
  ReminderViewModel(this.repository, this.scheduler);
  final SettingsRepository repository;
  final ReminderScheduler scheduler;
  Future<void> _pending = Future.value();
  bool _loggingOut = false;

  @override
  ReminderState build() {
    _pending = Future.microtask(_load);
    return ReminderState(available: scheduler.available, busy: scheduler.available);
  }

  Future<void> _load() async {
    if (!scheduler.available) return;
    await _run(() async {
      final setting = await repository.load();
      if (ref.mounted) state = state.copyWith(setting: setting);
    });
  }

  Future<void> setEnabled(bool enabled) async {
    if (!state.available || state.busy || _loggingOut) return;
    _pending = _run(() async {
      if (enabled && !await scheduler.requestPermission()) {
        await _apply(state.setting.copyWith(enabled: false));
        if (ref.mounted) state = state.copyWith(message: reminderDenied);
        return;
      }
      await _apply(state.setting.copyWith(enabled: enabled));
    });
    await _pending;
  }

  Future<void> changeTime(int hour, int minute) async {
    final setting = state.setting.copyWith(hour: hour, minute: minute);
    if (!state.available || state.busy || _loggingOut || !setting.validTime) return;
    _pending = _run(() => _apply(setting));
    await _pending;
  }

  Future<void> _apply(ReminderSetting setting) async {
    await _schedule(setting);
    try {
      await repository.save(setting);
    } catch (_) {
      await _schedule(state.setting);
      rethrow;
    }
    if (ref.mounted) state = state.copyWith(setting: setting);
  }

  Future<void> _schedule(ReminderSetting setting) async {
    if (setting.enabled) {
      await scheduler.schedule(setting);
    } else {
      await scheduler.cancel();
    }
  }

  Future<void> logout() async {
    if (!scheduler.available) return;
    _loggingOut = true;
    try {
      await _pending;
      await scheduler.cancel();
      final setting = state.setting.copyWith(enabled: false);
      await repository.save(setting);
      if (ref.mounted) state = state.copyWith(setting: setting, busy: false);
    } finally {
      _loggingOut = false;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (!ref.mounted) return;
    state = state.copyWith(busy: true);
    try {
      await action();
    } catch (_) {
      if (ref.mounted) state = state.copyWith(message: reminderError);
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false, message: state.message);
    }
  }
}
