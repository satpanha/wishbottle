import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_client.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import 'package:wish_bottle/features/auth/domain/auth_repository.dart';

import '../helpers/fixtures.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/fake_reminder_dependencies.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('register/login persist token, restore attaches it, logout clears it', _roundTrip);
  test('401 expires session even if clearing storage fails', _unauthorized);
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
  await _register(repo);
  expect(storage.token, 'test-token');
  _registrationPayload(adapter);
  expect((await repo.restoreSession())?.id, 'user-1');
  expect(adapter.requests.last.headers['Authorization'], 'Bearer test-token');
  await repo.login(email: 'kind@example.com', password: 'password');
  expect(adapter.requests.last.headers.containsKey('Authorization'), isFalse);
  await repo.logout();
  expect(storage.token, isNull);
  await settleProviders();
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

void _registrationPayload(StubAdapter adapter) {
  expect(adapter.requests.single.data, {
    'email': 'kind@example.com',
    'password': 'password',
    'name': 'Kind',
  });
}

Future<void> _register(AuthRepository repo) async {
  final user = await repo.register(email: 'kind@example.com', password: 'password', name: 'Kind');
  expect(user.id, 'user-1');
}
