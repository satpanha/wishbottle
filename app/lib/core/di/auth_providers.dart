import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/auth_remote_data_source.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/settings/data/reminder_auth_repository.dart';
import 'network_providers.dart';
import 'settings_providers.dart';
import 'dart:async';

final authRemoteDataSourceProvider = Provider(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ReminderAuthRepository(
    AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider), ref.watch(tokenStorageProvider)),
    () => ref.read(reminderViewModelProvider).logout(),
  ),
);
final _authNotifierProvider = NotifierProvider.family<AuthViewModel, AuthState, AuthRepository>(
  AuthViewModel.new,
);
final authStateProvider = Provider<AuthState>((ref) {
  ref.watch(authViewModelProvider);
  return ref.watch(_authNotifierProvider(ref.watch(authRepositoryProvider)));
});
final authViewModelProvider = Provider<AuthViewModel>((ref) {
  final notifier = _authNotifierProvider(ref.watch(authRepositoryProvider));
  final sessionSubscription = ref.container.listen(notifier, (before, after) {
    final changed = before?.user?.id != after.user?.id;
    final signedOut =
        after.status == AuthStatus.signedOut && before?.status != AuthStatus.signedOut;
    if (changed || signedOut) {
      unawaited(ref.read(reminderViewModelProvider).sessionChanged(after.user?.id));
    }
  });
  ref.onDispose(sessionSubscription.close);
  return ref.watch(notifier.notifier);
});
