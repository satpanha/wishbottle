import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/network/api_client.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import 'package:wish_bottle/core/utils/constants.dart';

import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';

void main() {
  test('401 retries persistent deletion until it succeeds', _retryDeletion);
  test('successful login stops deletion retries and permits the new token', _newSession);
  test('disposing the interceptor stops deletion retries', _dispose);
}

Future<void> _retryDeletion() async {
  final storage = MemoryTokenStorage()
    ..token = 'expired'
    ..failClear = true;
  var expired = false;
  final dio = _client(storage, () => expired = true);
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  expect(expired, isTrue);
  expect(storage.clearCalls, 1);
  await Future<void>.delayed(tokenDeletionRetryDelay);
  expect(storage.clearCalls, 2);
  storage.failClear = false;
  await Future<void>.delayed(tokenDeletionRetryDelay);
  expect(storage.token, isNull);
  expect(storage.clearCalls, 3);
  await Future<void>.delayed(tokenDeletionRetryDelay);
  expect(storage.clearCalls, 3);
}

Future<void> _newSession() async {
  final storage = MemoryTokenStorage()
    ..token = 'expired'
    ..failClear = true;
  final dio = _client(storage, () {});
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  final adapter = StubAdapter((_) => jsonResponse({}));
  dio.httpClientAdapter = adapter;
  await ApiClient(dio).post('/auth/login', {});
  await storage.write('new-token');
  await Future<void>.delayed(tokenDeletionRetryDelay);
  expect(storage.clearCalls, 1);
  expect(storage.token, 'new-token');
  await ApiClient(dio).get('/me');
  expect(adapter.requests.last.headers['Authorization'], 'Bearer new-token');
}

Future<void> _dispose() async {
  final storage = MemoryTokenStorage()
    ..token = 'expired'
    ..failClear = true;
  final dio = _client(storage, () {});
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  (dio.interceptors.last as AuthInterceptor).dispose();
  await Future<void>.delayed(tokenDeletionRetryDelay);
  expect(storage.clearCalls, 1);
}

Dio _client(MemoryTokenStorage storage, void Function() onUnauthorized) {
  final dio = Dio()
    ..httpClientAdapter = StubAdapter(
      (_) => jsonResponse({
        'error': {'code': 'UNAUTHORIZED', 'message': 'Unauthorized'},
      }, status: 401),
    );
  final interceptor = AuthInterceptor(storage, onUnauthorized);
  dio.interceptors.add(interceptor);
  addTearDown(interceptor.dispose);
  addTearDown(dio.close);
  return dio;
}
