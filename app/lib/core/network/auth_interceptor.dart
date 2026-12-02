import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import '../utils/constants.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage, this.onUnauthorized);
  final TokenStorage storage;
  final void Function() onUnauthorized;
  bool _expired = false, _authenticating = false, _disposed = false;
  Timer? _deletionRetry;
  Future<void>? _deletion;
  static const _sessionKey = 'wishBottleSession';
  int _session = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.extra[_sessionKey] = _session;
    if (options.path.startsWith('/auth/')) {
      _authenticating = true;
      _deletionRetry?.cancel();
      await _deletion;
      return handler.next(options);
    }
    options.headers.remove('Authorization');
    try {
      final token = _expired ? null : await storage.read();
      if (!_expired && token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    } catch (_) {
      handler.reject(DioException(requestOptions: options));
    }
  }

  @override
  void onResponse(Response<Object?> response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.path.startsWith('/auth/')) {
      _session++;
      _authenticating = false;
      _expired = false;
      _deletionRetry?.cancel();
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.requestOptions.path.startsWith('/auth/')) {
      _authenticating = false;
      _scheduleDeletion();
    } else if (err.response?.statusCode == 401 && await _sentByCurrentSession(err.requestOptions)) {
      _expired = true;
      onUnauthorized();
      await _deleteStoredToken();
    }
    handler.next(err);
  }

  bool _matchesSession(RequestOptions options) =>
      options.extra[_sessionKey] == _session && !_authenticating && !_disposed;

  Future<bool> _sentByCurrentSession(RequestOptions options) async {
    if (!_matchesSession(options)) return false;
    try {
      final token = _expired ? null : await storage.read();
      return _matchesSession(options) &&
          options.headers['Authorization'] == (token == null ? null : 'Bearer $token');
    } catch (_) {
      return false;
    }
  }

  Future<void> _deleteStoredToken() =>
      _deletion ??= _attemptDeletion().whenComplete(() => _deletion = null);

  Future<void> _attemptDeletion() async {
    try {
      await storage.clear();
    } catch (_) {
      _scheduleDeletion();
    }
  }

  void _scheduleDeletion() {
    _deletionRetry?.cancel();
    if (_expired && !_authenticating && !_disposed) {
      _deletionRetry = Timer(tokenDeletionRetryDelay, () => unawaited(_deleteStoredToken()));
    }
  }

  void dispose() {
    _disposed = true;
    _deletionRetry?.cancel();
  }
}
