import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_remote_data_source.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/home/data/home_remote_data_source.dart';
import '../../features/home/data/home_repository_impl.dart';
import '../../features/home/domain/home_repository.dart';
import '../../features/home/domain/home_snapshot.dart';
import '../../features/home/presentation/home_view_model.dart';
import '../../features/profile/data/profile_remote_data_source.dart';
import '../../features/profile/data/profile_repository_impl.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_state.dart';
import '../../features/profile/presentation/profile_view_model.dart';
import '../../features/profile/presentation/shared_home_state.dart';
import '../../features/vision/data/vision_remote_data_source.dart';
import '../../features/vision/data/vision_repository_impl.dart';
import '../../features/vision/domain/vision.dart';
import '../../features/vision/domain/vision_repository.dart';
import '../../features/vision/presentation/create_vision_view_model.dart';
import '../../features/vision/presentation/vision_state.dart';
import '../../features/vision/presentation/vision_view_model.dart';
import '../network/api_client.dart';
import '../network/api_config.dart';
import '../network/auth_interceptor.dart';
import '../routing/app_router.dart';
import '../storage/secure_token_storage.dart';
import '../storage/token_storage.dart';
import '../utils/constants.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => const SecureTokenStorage(FlutterSecureStorage()),
);

final Provider<Dio> dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: validateApiBaseUrl(apiBaseUrl),
      connectTimeout: requestTimeout,
      receiveTimeout: requestTimeout,
      sendTimeout: requestTimeout,
      followRedirects: false,
      contentType: Headers.jsonContentType,
    ),
  );
  final authInterceptor = AuthInterceptor(
    ref.watch(tokenStorageProvider),
    () => ref.read(authViewModelProvider).sessionExpired(),
  );
  dio.interceptors.add(authInterceptor);
  ref.onDispose(authInterceptor.dispose);
  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider((ref) => ApiClient(ref.watch(dioProvider)));
final authRemoteDataSourceProvider = Provider(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider), ref.watch(tokenStorageProvider)),
);
final _authNotifierProvider = NotifierProvider.family<AuthViewModel, AuthState, AuthRepository>(
  AuthViewModel.new,
);
final authStateProvider = Provider<AuthState>(
  (ref) => ref.watch(_authNotifierProvider(ref.watch(authRepositoryProvider))),
);
final authViewModelProvider = Provider<AuthViewModel>(
  (ref) => ref.watch(_authNotifierProvider(ref.watch(authRepositoryProvider)).notifier),
);

final Provider<GoRouter> routerProvider = Provider<GoRouter>(createAppRouter);

final homeRemoteDataSourceProvider = Provider(
  (ref) => HomeRemoteDataSource(ref.watch(apiClientProvider)),
);
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  ref.watch(authStateProvider.select((auth) => auth.user?.id));
  return HomeRepositoryImpl(ref.watch(homeRemoteDataSourceProvider));
});
final _homeNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<HomeViewModel, HomeSnapshot, HomeRepository>(HomeViewModel.new, retry: (_, _) => null);
final homeStateProvider = Provider.autoDispose(
  (ref) => sharedHomeState(
    ref.watch(_homeNotifierProvider(ref.watch(homeRepositoryProvider))),
    ref.watch(profileStateProvider),
  ),
);
final homeViewModelProvider = Provider.autoDispose(
  (ref) => ref.watch(_homeNotifierProvider(ref.watch(homeRepositoryProvider)).notifier),
);

final visionRemoteDataSourceProvider = Provider(
  (ref) => VisionRemoteDataSource(ref.watch(apiClientProvider)),
);
final visionRepositoryProvider = Provider<VisionRepository>((ref) {
  ref.watch(authStateProvider.select((auth) => auth.user?.id));
  return VisionRepositoryImpl(ref.watch(visionRemoteDataSourceProvider));
});

typedef _VisionDependencies = ({
  VisionRepository repository,
  void Function() changed,
  void Function() deleted,
  void Function(Vision) created,
});
final _visionDependenciesProvider = Provider<_VisionDependencies>(
  (ref) => (
    repository: ref.watch(visionRepositoryProvider),
    changed: () => ref.invalidate(homeRepositoryProvider),
    deleted: () => ref.read(routerProvider).go('/'),
    created: (vision) {
      ref.invalidate(homeRepositoryProvider);
      ref.read(routerProvider).go('/visions/${vision.id}/review');
    },
  ),
);
final _createNotifierProvider = NotifierProvider.autoDispose
    .family<CreateVisionViewModel, VisionState, _VisionDependencies>(
      (dependencies) => CreateVisionViewModel(dependencies.repository, dependencies.created),
    );
final createVisionStateProvider = Provider.autoDispose(
  (ref) => ref.watch(_createNotifierProvider(ref.watch(_visionDependenciesProvider))),
);
final createVisionViewModelProvider = Provider.autoDispose(
  (ref) => ref.watch(_createNotifierProvider(ref.watch(_visionDependenciesProvider)).notifier),
);

final _visionNotifierProvider = NotifierProvider.autoDispose
    .family<VisionViewModel, VisionState, (_VisionDependencies, String)>((dependencies) {
      final (wiring, id) = dependencies;
      return VisionViewModel(wiring.repository, id, wiring.changed, wiring.deleted);
    });
final visionStateProvider = Provider.autoDispose.family<VisionState, String>((ref, id) {
  final provider = _visionNotifierProvider((ref.watch(_visionDependenciesProvider), id));
  ref.listen(provider, (before, after) {
    final result = after.completion;
    if (result != null && result != before?.completion) {
      ref.read(profileViewModelProvider).applyCompletion(result);
    }
  });
  return ref.watch(provider);
});
final visionViewModelProvider = Provider.autoDispose.family<VisionViewModel, String>(
  (ref, id) =>
      ref.watch(_visionNotifierProvider((ref.watch(_visionDependenciesProvider), id)).notifier),
);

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
