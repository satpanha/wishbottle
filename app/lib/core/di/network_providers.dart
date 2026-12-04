import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';
import '../network/api_config.dart';
import '../network/auth_interceptor.dart';
import '../storage/secure_token_storage.dart';
import '../storage/token_storage.dart';
import '../utils/constants.dart';
import 'auth_providers.dart';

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
