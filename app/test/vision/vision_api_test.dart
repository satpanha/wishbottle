import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/utils/constants.dart';
import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_draft.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('providers load home and create a plan through the fake API', _loadAndCreate);
  test('all plan node PATCH bodies use only their contract fields', _patch);
  test('all DELETE endpoints accept empty 204 responses', _delete);
  test('PATCH/DELETE/list failures preserve safe API messages', _errors);
}

Future<(ProviderContainer, StubAdapter)> _container({int? failureStatus}) async {
  final adapter = StubAdapter((request) => _response(request, failureStatus));
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))..httpClientAdapter = adapter;
  final container = ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(dio),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(dio.close);
  container.read(authStateProvider);
  await settleProviders();
  return (container, adapter);
}

ResponseBody _response(RequestOptions request, int? failureStatus) {
  if (failureStatus != null) {
    return jsonResponse({
      'error': {'code': 'ERROR', 'message': 'Safe error'},
    }, status: failureStatus);
  }
  if (request.method == 'DELETE') return ResponseBody.fromString('', 204);
  return jsonResponse(switch (request.path) {
    '/me' => userJson,
    '/today' => todayJson,
    '/visions' when request.method == 'GET' => [visionJson],
    _ => visionJson,
  }, status: request.method == 'POST' ? 201 : 200);
}

Future<void> _loadAndCreate() async {
  final (container, adapter) = await _container();
  final subscription = container.listen(homeStateProvider, (_, _) {});
  addTearDown(subscription.close);
  await container.read(homeViewModelProvider).future;
  await container.read(profileViewModelProvider).future;
  await container.pump();
  final home = container.read(homeStateProvider).requireValue;
  expect(home.today.items.single.activity.id, 'activity-1');
  expect(home.visions.single.title, 'Learn');
  final repository = container.read(visionRepositoryProvider);
  final vision = await repository.create(
    const VisionDraft(title: 'Learn', description: '', targetDate: '2026-12-31'),
  );
  expect(vision.missions.single.tasks.single.activities.single.title, 'Read');
  _expectCreateRequest(adapter);
}

void _expectCreateRequest(StubAdapter adapter) {
  final request = adapter.requests.last;
  expect(request.method, 'POST');
  expect(request.data, {'title': 'Learn', 'description': '', 'targetDate': '2026-12-31'});
  expect(request.receiveTimeout, planRequestTimeout);
  expect(
    adapter.requests.map((request) => request.path),
    containsAll(['/me', '/today', '/visions']),
  );
}

List<PlanEntry> _entries() {
  final vision = Vision.fromJson(visionJson);
  return [
    PlanEntry.vision(vision),
    PlanEntry.mission(vision.missions.single),
    PlanEntry.task(vision.missions.single.tasks.single),
    PlanEntry.activity(vision.missions.single.tasks.single.activities.single),
  ];
}

Future<void> _patch() async {
  final (container, adapter) = await _container();
  final expected = [
    {'title': 'Learn', 'description': '', 'targetDate': '2026-12-31'},
    {'title': 'Week 1', 'description': 'Begin gently'},
    {'title': 'Start', 'description': 'A small step', 'dueDate': '2026-12-01'},
    {'title': 'Read', 'estimatedMinutes': 10},
  ];
  final entries = _entries();
  for (var index = 0; index < entries.length; index++) {
    await container.read(visionRepositoryProvider).update(entries[index]);
    final request = adapter.requests.last;
    expect(request.method, 'PATCH');
    expect(request.path, '/${entries[index].kind.name}/${entries[index].id}');
    expect(request.data, expected[index]);
  }
}

Future<void> _delete() async {
  final (container, adapter) = await _container();
  for (final entry in _entries()) {
    await container.read(visionRepositoryProvider).delete(entry);
    expect(adapter.requests.last.method, 'DELETE');
    expect(adapter.requests.last.path, '/${entry.kind.name}/${entry.id}');
    expect(adapter.requests.last.data, isEmpty);
  }
}

Future<void> _errors() async {
  final (container, _) = await _container(failureStatus: 404);
  final repository = container.read(visionRepositoryProvider);
  final matches = isA<ApiException>().having((error) => error.message, 'message', 'Safe error');
  await expectLater(repository.update(_entries().last), throwsA(matches));
  await expectLater(repository.delete(_entries().last), throwsA(matches));
  await expectLater(container.read(homeRemoteDataSourceProvider).visions(), throwsA(matches));
}
