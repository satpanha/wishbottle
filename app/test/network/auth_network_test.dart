import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_client.dart';
import 'package:wish_bottle/core/network/api_config.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import 'package:wish_bottle/features/auth/domain/auth_repository.dart';

import '../helpers/fixtures.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/fake_reminder_dependencies.dart';

void main() {
  test('register/login persist token, restore attaches it, logout clears it', _roundTrip);
  test('401 expires session even if clearing storage fails', _unauthorized);
  test('public auth errors preserve session and contract message', _loginError);
  test('malformed responses and transport failures are sanitized', _errors);
  test('500 SQL-like messages and unknown HTTP statuses are sanitized', _serverErrors);
  test('only contract HTTP statuses expose server messages', _contractErrors);
  test('remote API configuration requires HTTPS', _baseUrl);
}

Future<void> _roundTrip() async {
  final storage = MemoryTokenStorage();
  final scheduler = FakeReminderScheduler();
  final container = _container(storage, scheduler);
  addTearDown(container.dispose);
  final adapter = _authAdapter();
  container.read(dioProvider).httpClientAdapter = adapter;
  final AuthRepository repo = container.read(authRepositoryProvider);
  expect(await repo.restoreSession(), isNull);
  final user = await repo.register(
    email: 'kind@example.com',
    password: 'password',
    name: 'Kind',
  );
  expect(user.id, 'user-1');
  expect(storage.token, 'test-token');
  _registrationPayload(adapter);
  expect((await repo.restoreSession())?.id, 'user-1');
  expect(adapter.requests.last.headers['Authorization'], 'Bearer test-token');
  await repo.login(email: 'kind@example.com', password: 'password');
  expect(adapter.requests.last.headers.containsKey('Authorization'), isFalse);
  await repo.logout();
  expect(storage.token, isNull);
  expect(scheduler.cancellations, 1);
}

StubAdapter _authAdapter() => StubAdapter(
  (request) => jsonResponse(
    request.path == '/me' ? userJson : {'token': 'test-token', 'user': userJson},
  ),
);

ProviderContainer _container(MemoryTokenStorage storage, FakeReminderScheduler scheduler) =>
    ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
    );

Future<void> _unauthorized() async {
  final storage = MemoryTokenStorage()
    ..token = 'expired'
    ..failClear = true;
  var expired = 0;
  final adapter = StubAdapter(_unauthorizedResponse);
  final dio = Dio()..httpClientAdapter = adapter;
  addTearDown(dio.close);
  final interceptor = AuthInterceptor(storage, () => expired++);
  dio.interceptors.add(interceptor);
  addTearDown(interceptor.dispose);
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  expect(expired, 1);
  expect(storage.token, 'expired');
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  expect(adapter.requests.last.headers.containsKey('Authorization'), isFalse);
  expect(expired, 2);
  storage.failClear = false;
  await expectLater(ApiClient(dio).get('/me'), throwsA(isA<ApiException>()));
  expect(storage.token, isNull);
}

ResponseBody _unauthorizedResponse(RequestOptions request) => jsonResponse({
  'error': {'code': 'UNAUTHORIZED', 'message': 'Unauthorized'},
}, status: 401);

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

void _registrationPayload(StubAdapter adapter) {
  expect(adapter.requests.single.data, {
    'email': 'kind@example.com',
    'password': 'password',
    'name': 'Kind',
  });
}
