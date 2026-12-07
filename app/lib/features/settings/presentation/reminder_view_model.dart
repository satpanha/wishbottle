import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/constants.dart';
import '../domain/reminder_scheduler.dart';
import '../domain/reminder_setting.dart';
import '../domain/settings_repository.dart';
import 'reminder_operations.dart';
import 'reminder_state.dart';

class ReminderViewModel extends Notifier<ReminderState> {
  ReminderViewModel(this.repository, this.scheduler);
  final SettingsRepository repository;
  final ReminderScheduler scheduler;
  final _operations = ReminderOperations();
  int _generation = 0;
  bool _sessionKnown = false, _resetRequired = false;
  String? _userId;
  Timer? _retry;

  @override
  ReminderState build() {
    ref.onDispose(() => _retry?.cancel());
    Future.microtask(() async {
      if (!_sessionKnown) await _refresh();
    });
    return ReminderState(available: scheduler.available, busy: scheduler.available);
  }

  bool _current(int generation) => ref.mounted && generation == _generation;
  ReminderSetting get _defaults => ReminderSetting(ownerId: _userId);

  Future<void> sessionChanged(String? userId) async {
    if (_sessionKnown && userId == _userId) return;
    _sessionKnown = true;
    _userId = userId;
    _generation++;
    _retry?.cancel();
    _resetRequired = _resetRequired || userId == null;
    state = ReminderState(available: scheduler.available, setting: _defaults);
    await _refresh();
  }

  Future<void> logout() {
    _sessionKnown = false;
    return sessionChanged(null);
  }

  Future<void> reconcile() async {
    if (state.busy) return;
    await _refresh();
  }

  Future<void> _refresh() async {
    if (!scheduler.available) return;
    await _run((generation) async {
      if (_resetRequired || (_sessionKnown && _userId == null)) {
        await _reset(generation);
      } else {
        await _restore(generation);
      }
    });
  }

  Future<void> _restore(int generation) async {
    final saved = await repository.load();
    if (!_current(generation)) return;
    if (_sessionKnown && saved.ownerId != _userId) {
      _resetRequired = true;
      await _reset(generation);
      return;
    }
    if (saved.enabled) {
      await _apply(saved, generation);
    } else {
      state = state.copyWith(setting: saved);
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (!state.available || state.busy || _resetRequired || (_sessionKnown && _userId == null)) {
      return;
    }
    await _run((generation) async {
      final allowed = !enabled || await scheduler.requestPermission();
      if (!_current(generation)) return;
      await _apply(state.setting.copyWith(enabled: enabled && allowed), generation);
      if (!allowed && _current(generation)) state = state.copyWith(message: reminderDenied);
    });
  }

  Future<void> changeTime(int hour, int minute) async {
    final setting = state.setting.copyWith(hour: hour, minute: minute);
    if (!state.available ||
        state.busy ||
        _resetRequired ||
        !setting.validTime ||
        (_sessionKnown && _userId == null)) {
      return;
    }
    await _run((generation) => _apply(setting, generation));
  }

  Future<void> _apply(ReminderSetting setting, int generation) => _operations.run(() async {
    if (!_current(generation)) return;
    final allowed = !setting.enabled || await scheduler.hasPermission();
    if (!_current(generation)) return;
    final next = allowed ? setting : setting.copyWith(enabled: false);
    final previous = state.setting;
    if (!next.enabled) {
      await _disable(next);
    } else {
      await _enable(next, previous, generation);
    }
    if (_current(generation)) {
      state = state.copyWith(setting: next, message: allowed ? null : reminderDenied);
    }
  });

  Future<void> _disable(ReminderSetting setting) async {
    state = state.copyWith(setting: setting);
    try {
      await clearReminder(repository, scheduler, setting);
    } catch (_) {
      _resetRequired = true;
      _retryCleanup();
      rethrow;
    }
  }

  Future<void> _enable(ReminderSetting next, ReminderSetting previous, int generation) async {
    await scheduler.schedule(next);
    if (!_current(generation)) return;
    try {
      await repository.save(next);
    } catch (_) {
      if (_current(generation)) await _schedule(previous);
      rethrow;
    }
  }

  Future<void> _schedule(ReminderSetting setting) =>
      setting.enabled ? scheduler.schedule(setting) : scheduler.cancel();

  Future<void> _reset(int generation) async {
    _resetRequired = true;
    if (_current(generation)) state = state.copyWith(setting: _defaults);
    try {
      await _operations.run(() async {
        if (!_current(generation)) return;
        await clearReminder(repository, scheduler, _defaults);
        if (_current(generation)) {
          _resetRequired = false;
          _retry?.cancel();
        }
      });
    } catch (_) {
      if (_current(generation)) {
        _retryCleanup();
      }
      rethrow;
    }
  }

  void _retryCleanup() {
    _retry?.cancel();
    _retry = Timer(reminderCleanupRetryDelay, () => unawaited(reconcile()));
  }

  Future<void> _run(Future<void> Function(int) action) async {
    if (!ref.mounted) return;
    final generation = _generation;
    state = state.copyWith(busy: true);
    try {
      await action(generation);
    } catch (_) {
      if (_current(generation)) state = state.copyWith(message: reminderError);
    } finally {
      if (_current(generation)) state = state.copyWith(busy: false, message: state.message);
    }
  }
}
