import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('reloads serialize even when responses become ready out of order', _loads);
  test('reload waits for mutation and its authoritative refresh', _mutation);
}

Future<void> _loads() async {
  final old = Completer<Vision>(), newer = Completer<Vision>();
  final responses = [old.future, newer.future];
  final fake = FakeVisionRepository()..loading = () => responses.removeAt(0);
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  final reload = container.read(visionViewModelProvider('vision-1')).load();
  await settleProviders();
  final latest = Vision.fromJson({...visionJson, 'title': 'Latest'});
  newer.complete(latest);
  await settleProviders();
  expect(fake.loaded, hasLength(1));
  old.complete(fake.current);
  await reload;
  expect(container.read(visionStateProvider('vision-1')).vision, latest);
}

Future<void> _mutation() async {
  final save = Completer<void>();
  final fake = FakeVisionRepository()..saving = () => save.future;
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  final vm = container.read(visionViewModelProvider('vision-1'));
  final mutation = vm.update(PlanEntry.vision(fake.current));
  final reload = vm.load();
  await settleProviders();
  expect(fake.loaded, hasLength(1));
  fake.current = Vision.fromJson({...visionJson, 'title': 'Saved'});
  save.complete();
  await mutation;
  await reload;
  expect(container.read(visionStateProvider('vision-1')).vision!.title, 'Saved');
}
