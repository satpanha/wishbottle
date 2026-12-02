import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

const activity = PlanEntry(kind: PlanKind.activities, id: 'activity-1', title: 'Read', minutes: 10);

void main() {
  test('loads saved vision and reloads authoritative state after edits', _update);
  test('delete reloads capacity and task state from the server', _delete);
  test('failure retains the plan, exposes safe errors, and supports retry', _failure);
  test('initial load failure can be retried', _loadFailure);
  test('prevents concurrent mutations', _pending);
  test('deleting the vision returns home without fetching its deleted id', _deleteVision);
}

Future<void> _update() async {
  final fake = FakeVisionRepository();
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  final vm = container.read(visionViewModelProvider('vision-1'));
  final changed = activity.copyWith(title: 'Practice', minutes: 15);
  fake.current = Vision.fromJson({...visionJson, 'title': 'Updated by server'});
  await vm.update(changed);
  expect(fake.updated.single, changed);
  expect(fake.loaded, ['vision-1', 'vision-1']);
  expect(container.read(visionStateProvider('vision-1')).vision!.title, 'Updated by server');
  expect(container.read(visionStateProvider('vision-1')).isLoading, isFalse);
}

Future<void> _delete() async {
  final fake = FakeVisionRepository();
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  fake.current = Vision.fromJson({
    ...visionJson,
    'missions': <Object>[],
    'bottle': {'color': '#7772b5', 'capacity': 0, 'balls': 0, 'isFull': false},
  });
  await container.read(visionViewModelProvider('vision-1')).delete(activity);
  final result = container.read(visionStateProvider('vision-1'));
  expect(fake.deleted.single, activity);
  expect(result.vision!.bottle.capacity, 0);
  expect(result.vision!.missions, isEmpty);
}

Future<void> _failure() async {
  final fake = FakeVisionRepository();
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  fake.failure = const ApiException('This item is no longer available.');
  final vm = container.read(visionViewModelProvider('vision-1'));
  await vm.update(activity);
  expect(container.read(visionStateProvider('vision-1')).vision, fake.current);
  expect(
    container.read(visionStateProvider('vision-1')).error,
    'This item is no longer available.',
  );
  fake.failure = StateError('private');
  await vm.delete(activity);
  expect(
    container.read(visionStateProvider('vision-1')).error,
    'Something went wrong. Please try again.',
  );
  fake.failure = null;
  await vm.load();
  expect(container.read(visionStateProvider('vision-1')).error, isNull);
}

Future<void> _loadFailure() async {
  final fake = FakeVisionRepository()..failure = const ApiException('Vision not found.');
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  expect(container.read(visionStateProvider('vision-1')).error, 'Vision not found.');
  fake.failure = null;
  await container.read(visionViewModelProvider('vision-1')).load();
  expect(container.read(visionStateProvider('vision-1')).vision, fake.current);
}

Future<void> _pending() async {
  final pending = Completer<void>();
  final fake = FakeVisionRepository()..saving = () => pending.future;
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  final vm = container.read(visionViewModelProvider('vision-1'));
  final request = vm.update(activity);
  await vm.delete(activity);
  expect(fake.deleted, isEmpty);
  pending.complete();
  await request;
  expect(container.read(visionStateProvider('vision-1')).isLoading, isFalse);
}

Future<void> _deleteVision() async {
  final fake = FakeVisionRepository();
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  await container.read(visionViewModelProvider('vision-1')).delete(PlanEntry.vision(fake.current));
  expect(fake.loaded, ['vision-1']);
  expect(container.read(routerProvider).routeInformationProvider.value.uri.path, '/');
}
