import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('replan success refreshes vision and clears overdue banner state', _success);
  test('double tap sends one request and exposes progress', _doubleTap);
  test('a replan response after disposal cannot reload or publish stale state', _disposed);
  for (final entry in {
    409: 'Your plan changed while re-planning. Please try again.',
    429: 'You have used all re-plans for now. Try again later.',
    500: 'Unable to re-plan right now. Please try again.',
  }.entries) {
    test('replan ${entry.key} maps to safe message', () => _failure(entry.key, entry.value));
  }
}

Future<void> _disposed() async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..replanning = () => pending.future;
  final container = ProviderContainer(
    overrides: [visionRepositoryProvider.overrideWithValue(fake)],
  );
  container.listen(visionStateProvider('vision-1'), (_, _) {});
  await settleProviders();
  final replan = container.read(visionViewModelProvider('vision-1')).replan();
  container.dispose();
  pending.complete(fake.current);
  await replan;
  expect(fake.loaded, ['vision-1']);
}

Future<void> _success() async {
  final fake = FakeVisionRepository();
  final c = await visionContainer(fake);
  final sub = c.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(sub.close);
  await settleProviders();
  fake.replanning = () async =>
      fake.current = Vision.fromJson({...visionJson, 'overdueTaskCount': 0});
  await c.read(visionViewModelProvider('vision-1')).replan();
  expect(fake.replans, ['vision-1']);
  expect(fake.loaded.length, 2);
  expect(c.read(visionStateProvider('vision-1')).vision!.overdueTaskCount, 0);
}

Future<void> _doubleTap() async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..replanning = () => pending.future;
  final c = await visionContainer(fake);
  final sub = c.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(sub.close);
  await settleProviders();
  final vm = c.read(visionViewModelProvider('vision-1'));
  final first = vm.replan();
  await vm.replan();
  expect(c.read(visionStateProvider('vision-1')).isReplanning, isTrue);
  expect(fake.replans, ['vision-1']);
  pending.complete(fake.current);
  await first;
  expect(c.read(visionStateProvider('vision-1')).isReplanning, isFalse);
}

Future<void> _failure(int status, String message) async {
  final fake = FakeVisionRepository();
  final c = await visionContainer(fake);
  final sub = c.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(sub.close);
  await settleProviders();
  fake.failure = ApiException('private', statusCode: status);
  await c.read(visionViewModelProvider('vision-1')).replan();
  expect(c.read(visionStateProvider('vision-1')).error, message);
  expect(c.read(visionStateProvider('vision-1')).vision, isNotNull);
}
