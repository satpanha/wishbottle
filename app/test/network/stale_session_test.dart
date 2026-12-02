import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/auth/presentation/auth_state.dart';
import 'package:wish_bottle/core/network/api_client.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import 'package:wish_bottle/core/network/api_exception.dart';

import '../helpers/fixtures.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';

void main() {
  test('an old request 401 preserves a newer login session and token', _stale401);
  test('a request using a replaced token cannot expire its replacement', _replacedToken);
}

Future<void> _replacedToken() async {
  var expirations = 0;
  final storage = MemoryTokenStorage()..token = 'old-token';
  final pending = Completer<ResponseBody>();
  final sent = Completer<void>();
  final dio = Dio()
    ..httpClientAdapter = StubAdapter((_) {
      sent.complete();
      return pending.future;
    });
  final interceptor = AuthInterceptor(storage, () => expirations++);
  dio.interceptors.add(interceptor);
  addTearDown(interceptor.dispose);
  addTearDown(dio.close);
  final failure = expectLater(ApiClient(dio).get('/visions'), throwsA(isA<ApiException>()));
  await sent.future;
  await storage.write('replacement');
  pending.complete(jsonResponse({}, status: 401));
  await failure;
  expect(storage.token, 'replacement');
  expect(expirations, 0);
}

Future<void> _stale401() async {
  final pending = Completer<ResponseBody>();
  final sent = Completer<void>();
  final (container, storage) = _sessionContainer(pending, sent);
  await _restore(container);
  final failure = expectLater(
    container.read(apiClientProvider).get('/visions'),
    throwsA(isA<ApiException>().having((error) => error.statusCode, 'status', 401)),
  );
  await sent.future;
  await container.read(authViewModelProvider).login('kind@example.com', 'password');
  expect(storage.token, 'new-token');
  pending.complete(jsonResponse({}, status: 401));
  await failure;
  expect(container.read(authStateProvider).status, AuthStatus.signedIn);
  expect(storage.token, 'new-token');
  expect(storage.clearCalls, 0);
}

(ProviderContainer, MemoryTokenStorage) _sessionContainer(
  Completer<ResponseBody> pending,
  Completer<void> sent,
) {
  final storage = MemoryTokenStorage()..token = 'old-token';
  final dio = Dio()..httpClientAdapter = _adapter(pending, sent);
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      dioProvider.overrideWithValue(dio),
    ],
  );
  final interceptor = AuthInterceptor(
    storage,
    () => container.read(authViewModelProvider).sessionExpired(),
  );
  dio.interceptors.add(interceptor);
  addTearDown(interceptor.dispose);
  addTearDown(dio.close);
  addTearDown(container.dispose);
  return (container, storage);
}

StubAdapter _adapter(Completer<ResponseBody> pending, Completer<void> sent) => StubAdapter((
  request,
) {
  if (request.path == '/visions') {
    sent.complete();
    return pending.future;
  }
  return jsonResponse(request.path == '/me' ? userJson : {'token': 'new-token', 'user': userJson});
});

Future<void> _restore(ProviderContainer container) async {
  final restored = Completer<void>();
  final subscription = container.listen(authStateProvider, (_, state) {
    if (!restored.isCompleted && state.status == AuthStatus.signedIn) restored.complete();
  });
  addTearDown(subscription.close);
  await restored.future;
}
