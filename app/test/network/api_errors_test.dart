import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/network/api_client.dart';
import 'package:wish_bottle/core/network/api_config.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';

void main() {
  test('public auth errors preserve session and contract message', _loginError);
  test('malformed responses and transport failures are sanitized', _errors);
  test('500 SQL-like messages and unknown HTTP statuses are sanitized', _serverErrors);
  test('only contract HTTP statuses expose server messages', _contractErrors);
  test('remote API configuration requires HTTPS', _baseUrl);
}

Future<void> _loginError() async {
  final storage = MemoryTokenStorage()..token = 'saved';
  final dio = Dio()
    ..httpClientAdapter = StubAdapter(
      (_) => jsonResponse({
        'error': {'code': 'UNAUTHORIZED', 'message': 'invalid email or password'},
      }, status: 401),
    );
  addTearDown(dio.close);
  dio.interceptors.add(AuthInterceptor(storage, () => fail('public auth expired session')));
  await expectLater(
    ApiClient(dio).post('/auth/login', {}),
    throwsA(
      isA<ApiException>()
          .having((error) => error.message, 'message', 'invalid email or password')
          .having((error) => error.statusCode, 'status', 401),
    ),
  );
  expect(storage.token, 'saved');
}

Future<void> _errors() async {
  final dio = Dio()..httpClientAdapter = StubAdapter((_) => jsonResponse(['unexpected']));
  addTearDown(dio.close);
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  dio.httpClientAdapter = StubAdapter(
    (request) =>
        throw DioException(requestOptions: request, message: 'private connection data'),
  );
  await expectLater(
    ApiClient(dio).get('/me'),
    throwsA(
      isA<ApiException>().having(
        (error) => error.message,
        'message',
        'Unable to connect. Please try again.',
      ),
    ),
  );
}

Future<void> _serverErrors() async {
  final dio = Dio();
  addTearDown(dio.close);
  for (final status in [500, 502, 403, 418, 429]) {
    dio.httpClientAdapter = StubAdapter(
      (_) => jsonResponse({
        'error': {
          'code': 'INTERNAL_ERROR',
          'message': 'SQL error: SELECT password_hash FROM users',
        },
      }, status: status),
    );
    await expectLater(
      ApiClient(dio).get('/me'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Unable to connect. Please try again.',
        ),
      ),
    );
  }
}

Future<void> _contractErrors() async {
  final dio = Dio();
  addTearDown(dio.close);
  for (final status in [400, 401, 404, 409]) {
    dio.httpClientAdapter = StubAdapter(
      (_) => jsonResponse({
        'error': {'code': 'EXPECTED_ERROR', 'message': 'Safe contract message'},
      }, status: status),
    );
    await expectLater(
      ApiClient(dio).get('/me'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Safe contract message',
        ),
      ),
    );
  }
}

void _baseUrl() {
  expect(validateApiBaseUrl('http://localhost:3000'), 'http://localhost:3000');
  expect(validateApiBaseUrl('http://10.0.2.2:3000'), 'http://10.0.2.2:3000');
  expect(validateApiBaseUrl('https://api.example.com'), 'https://api.example.com');
  for (final invalid in [
    'http://api.example.com',
    'https://user:pass@api.example.com',
    'file:///private',
    'https://api.example.com?token=bad',
  ]) {
    expect(() => validateApiBaseUrl(invalid), throwsArgumentError);
  }
}
