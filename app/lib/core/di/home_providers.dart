import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/data/home_remote_data_source.dart';
import '../../features/home/data/home_repository_impl.dart';
import '../../features/home/domain/home_repository.dart';
import '../../features/home/domain/home_snapshot.dart';
import '../../features/home/presentation/home_view_model.dart';
import '../../features/profile/presentation/shared_home_state.dart';
import 'auth_providers.dart';
import 'network_providers.dart';
import 'profile_providers.dart';

final homeRemoteDataSourceProvider = Provider(
  (ref) => HomeRemoteDataSource(ref.watch(apiClientProvider)),
);
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  ref.watch(authStateProvider.select((auth) => auth.user?.id));
  return HomeRepositoryImpl(ref.watch(homeRemoteDataSourceProvider));
});
final _homeNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<HomeViewModel, HomeSnapshot, HomeRepository>(
      HomeViewModel.new,
      retry: (_, _) => null,
    );
final homeStateProvider = Provider.autoDispose(
  (ref) => sharedHomeState(
    ref.watch(_homeNotifierProvider(ref.watch(homeRepositoryProvider))),
    ref.watch(profileStateProvider),
  ),
);
final homeViewModelProvider = Provider.autoDispose(
  (ref) => ref.watch(_homeNotifierProvider(ref.watch(homeRepositoryProvider)).notifier),
);
