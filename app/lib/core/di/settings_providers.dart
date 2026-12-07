import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/settings/data/local_reminder_scheduler.dart';
import '../../features/settings/data/settings_local_data_source.dart';
import '../../features/settings/data/settings_repository_impl.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/domain/reminder_scheduler.dart';
import '../../features/settings/presentation/reminder_view_model.dart';
import '../../features/settings/presentation/reminder_state.dart';
import '../../features/settings/presentation/reminder_lifecycle_observer.dart';
import 'dart:async';

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(FlutterLocalNotificationsPlugin()),
);
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(SettingsLocalDataSource(SharedPreferencesAsync.new)),
);
typedef _ReminderDependencies = ({SettingsRepository repository, ReminderScheduler scheduler});
final _reminderDependenciesProvider = Provider<_ReminderDependencies>(
  (ref) => (
    repository: ref.watch(settingsRepositoryProvider),
    scheduler: ref.watch(reminderSchedulerProvider),
  ),
);
final _reminderNotifierProvider =
    NotifierProvider.family<ReminderViewModel, ReminderState, _ReminderDependencies>(
      (dependencies) => ReminderViewModel(dependencies.repository, dependencies.scheduler),
    );
final reminderStateProvider = Provider(
  (ref) => ref.watch(_reminderNotifierProvider(ref.watch(_reminderDependenciesProvider))),
);
final reminderViewModelProvider = Provider(
  (ref) =>
      ref.watch(_reminderNotifierProvider(ref.watch(_reminderDependenciesProvider)).notifier),
);

final reminderLifecycleProvider = Provider((ref) {
  final observer = ReminderLifecycleObserver(() {
    if (ref.mounted) unawaited(ref.read(reminderViewModelProvider).reconcile());
  });
  observer.start();
  ref.onDispose(observer.dispose);
  return observer;
});
