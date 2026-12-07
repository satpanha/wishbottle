import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/features/complete/domain/complete_result.dart';
import 'package:wish_bottle/features/complete/domain/constants.dart';
import 'package:wish_bottle/features/complete/domain/reflection_result.dart';
import 'package:wish_bottle/features/vision/presentation/vision_view_model.dart';
import 'package:wish_bottle/features/vision/presentation/vision_state.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('completion uses server progress and locks completed work', _success);
  test('duplicate taps and mutations wait for the completion flow', _duplicates);
  test('completion failure keeps the plan and permits retry', _failure);
  test('reflection validates, trims, retries, and keeps the completion', _reflection);
  test('reflection save prevents duplicate requests and dismissal', _pendingReflection);
  test('late completion is ignored when the provider is disposed', _disposed);
  test('celebration covers level, full bottle, both, and neither', _celebration);
}

Future<(ProviderContainer, VisionViewModel)> _setup(FakeVisionRepository fake) async {
  final container = await visionContainer(fake);
  final subscription = container.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(subscription.close);
  await settleProviders();
  return (container, container.read(visionViewModelProvider('vision-1')));
}

Future<void> _success() async {
  final fake = FakeVisionRepository();
  final (container, vm) = await _setup(fake);
  final activity = fake.current.missions.single.tasks.single.activities.single;
  await vm.complete(activity);
  final state = container.read(visionStateProvider('vision-1'));
  expect(state.vision!.bottle.balls, 1);
  expect(state.vision!.status, 'completed');
  expect(state.vision!.missions.single.tasks.single.completedAt, isNotNull);
  expect(state.completion!.xpGained, 130);
  expect(state.celebration, contains('level 2'));
  expect(state.isBusy, isTrue);
  vm.dismissCompletion();
  await settleProviders();
  await vm.complete(fake.current.missions.single.tasks.single.activities.single);
  expect(fake.completed, ['activity-1']);
  expect(container.read(visionStateProvider('vision-1')).isBusy, isFalse);
}

Future<void> _duplicates() async {
  final pending = Completer<CompleteResult>();
  final fake = FakeVisionRepository()..completing = () => pending.future;
  final (container, vm) = await _setup(fake);
  final activity = fake.current.missions.single.tasks.single.activities.single;
  final first = vm.complete(activity);
  await vm.complete(activity);
  await settleProviders();
  expect(fake.completed, ['activity-1']);
  pending.complete(CompleteResult.fromJson(completionJson));
  await first;
  await vm.complete(activity);
  await vm.load();
  expect(fake.completed, ['activity-1']);
  expect(container.read(visionStateProvider('vision-1')).completion, isNotNull);
}

Future<void> _failure() async {
  final fake = FakeVisionRepository();
  final (container, vm) = await _setup(fake);
  final activity = fake.current.missions.single.tasks.single.activities.single;
  fake.failure = const ApiException('Already completed.');
  await vm.complete(activity);
  final failed = container.read(visionStateProvider('vision-1'));
  expect(failed.error, 'Already completed.');
  expect(failed.vision!.bottle.balls, 0);
  expect(failed.completion, isNull);
  expect(failed.isBusy, isFalse);
  fake.failure = null;
  await vm.complete(activity);
  expect(container.read(visionStateProvider('vision-1')).vision!.bottle.balls, 1);
}

Future<void> _reflection() async {
  final fake = FakeVisionRepository();
  final (container, vm) = await _setup(fake);
  await vm.complete(fake.current.missions.single.tasks.single.activities.single);
  expect(await vm.saveReflection('  '), isFalse);
  expect(await vm.saveReflection('a' * (maximumReflectionLength + 1)), isFalse);
  expect(fake.reflections, isEmpty);
  fake.failure = StateError('private database error');
  expect(await vm.saveReflection('I tried'), isFalse);
  expect(
    container.read(visionStateProvider('vision-1')).reflectionError,
    'Something went wrong. Please try again.',
  );
  fake.failure = null;
  expect(await vm.saveReflection('  I tried  '), isTrue);
  expect(fake.reflections.last, ('activity-1', 'I tried'));
  expect(container.read(visionStateProvider('vision-1')).completion, isNotNull);
  vm.dismissCompletion();
  expect(await vm.saveReflection('No activity'), isFalse);
}

Future<void> _pendingReflection() async {
  final pending = Completer<ReflectionResult>();
  final fake = FakeVisionRepository()..reflecting = () => pending.future;
  final (container, vm) = await _setup(fake);
  await vm.complete(fake.current.missions.single.tasks.single.activities.single);
  final saving = vm.saveReflection('I showed up');
  expect(await vm.saveReflection('Again'), isFalse);
  vm.dismissCompletion();
  expect(container.read(visionStateProvider('vision-1')).completion, isNotNull);
  expect(fake.reflections, hasLength(1));
  pending.complete(const ReflectionResult(id: 'reflection-1'));
  expect(await saving, isTrue);
  expect(container.read(visionStateProvider('vision-1')).isSavingReflection, isFalse);
}

Future<void> _disposed() async {
  final pending = Completer<CompleteResult>();
  final fake = FakeVisionRepository()..completing = () => pending.future;
  final container = ProviderContainer();
  var changes = 0;
  final provider = NotifierProvider<VisionViewModel, VisionState>(
    () => VisionViewModel(
      fake,
      'vision-1',
      () => changes++,
      () {},
      container.read(achievementSharingProvider),
      () {},
    ),
  );
  container.listen(provider, (_, _) {});
  await settleProviders();
  final vm = container.read(provider.notifier);
  final completing = vm.complete(fake.current.missions.single.tasks.single.activities.single);
  await settleProviders();
  container.dispose();
  pending.complete(CompleteResult.fromJson(completionJson));
  await completing;
  expect(changes, 0);
}

void _celebration() {
  for (final full in [false, true]) {
    for (final level in [false, true]) {
      final result = _celebrationResult(full, level);
      final message = VisionState(completion: result).celebration;
      if (!full && !level) {
        expect(message, isNull);
      } else {
        expect(message, isNotNull);
        if (full) expect(message, contains('Your bottle is full!'));
        if (level) expect(message, contains('level 2'));
      }
    }
  }
}

CompleteResult _celebrationResult(bool full, bool level) => CompleteResult.fromJson({
  ...completionJson,
  'newBadges': <Object>[],
  'user': {'xp': 130, 'level': 2, 'leveledUp': level, 'currentStreak': 1, 'longestStreak': 1},
  'bottle': {'visionId': 'vision-1', 'balls': 1, 'capacity': 2, 'isFull': full, 'justFilled': full},
});
