import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/utils/constants.dart';
import '../helpers/fixtures.dart';
import '../helpers/stub_adapter.dart';

void main() {
  test(
    'replan uses POST and creation timeout; share uses GET and parses server text',
    _requests,
  );
}

Future<void> _requests() async {
  final adapter = StubAdapter(_respond);
  final dio = Dio()..httpClientAdapter = adapter;
  final c = ProviderContainer(overrides: [dioProvider.overrideWithValue(dio)]);
  addTearDown(c.dispose);
  addTearDown(dio.close);
  await c.read(visionRepositoryProvider).replan('vision-1');
  final request = adapter.requests.single;
  expect(request.method, 'POST');
  expect(request.path, '/visions/vision-1/replan');
  expect(request.data, isEmpty);
  expect(request.receiveTimeout, planRequestTimeout);
  final share = await c.read(visionRepositoryProvider).share('vision-1');
  expect(share.text, 'Shared by server');
  expect(share.currentStreak, 3);
  expect(adapter.requests.last.method, 'GET');
  expect(adapter.requests.last.path, '/visions/vision-1/share');
}

ResponseBody _respond(RequestOptions request) => jsonResponse(
  request.path.endsWith('/share')
      ? {'text': 'Shared by server', 'balls': 1, 'capacity': 1, 'level': 2, 'currentStreak': 3}
      : visionJson,
);
