import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_remote_data_source.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/auth_view_model.dart';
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
  dio.interceptors.add(
    AuthInterceptor(
      ref.watch(tokenStorageProvider),
      () => ref.read(authViewModelProvider).sessionExpired(),
    ),
  );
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
