import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/auth_state.dart';
import '../../features/profile/data/profile_remote_data_source.dart';
import '../../features/profile/data/profile_repository_impl.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_state.dart';
import '../../features/profile/presentation/profile_view_model.dart';
import 'auth_providers.dart';
import 'network_providers.dart';

final profileRemoteDataSourceProvider = Provider(
  (ref) => ProfileRemoteDataSource(ref.watch(apiClientProvider)),
);
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  ref.watch(authStateProvider.select((auth) => auth.user?.id));
  return ProfileRepositoryImpl(
    ref.watch(profileRemoteDataSourceProvider),
    ref.watch(authRepositoryProvider),
    () {
      if (ref.mounted) ref.read(authViewModelProvider).sessionExpired();
    },
  );
});
final _profileNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<ProfileViewModel, ProfileState, ProfileRepository>(
      ProfileViewModel.new,
      retry: (_, _) => null,
    );
final profileStateProvider = Provider<AsyncValue<ProfileState>>((ref) {
  if (ref.watch(authStateProvider).status != AuthStatus.signedIn) return const AsyncLoading();
  return ref.watch(_profileNotifierProvider(ref.watch(profileRepositoryProvider)));
});
final profileViewModelProvider = Provider.autoDispose(
  (ref) => ref.watch(_profileNotifierProvider(ref.watch(profileRepositoryProvider)).notifier),
);
