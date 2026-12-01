import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage, this.onUnauthorized);
  final TokenStorage storage;
  final void Function() onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.path.startsWith('/auth/')) return handler.next(options);
    try {
      final token = await storage.read();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } catch (_) {
      handler.reject(DioException(requestOptions: options));
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !err.requestOptions.path.startsWith('/auth/')) {
      try {
        await storage.clear();
      } catch (_) {
        // A storage failure must still complete the failed HTTP request.
      }
      onUnauthorized();
    }
    handler.next(err);
  }
}
