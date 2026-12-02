import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_draft.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/vision_test_container.dart';

const draft = VisionDraft(title: ' Learn ', description: 'Small steps', targetDate: '2026-12-31');

void main() {
  test('create trims title, blocks duplicate submits, then navigates to review', _create);
  test('creation exposes API errors and sanitizes unexpected failures', _errors);
  test('leaving the create screen ignores the pending response', _dispose);
}

Future<void> _create() async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..creating = () => pending.future;
  final container = await visionContainer(fake);
  final subscription = container.listen(createVisionStateProvider, (_, _) {});
  addTearDown(subscription.close);
  final vm = container.read(createVisionViewModelProvider);
  final request = vm.create(draft);
  expect(container.read(createVisionStateProvider).isLoading, isTrue);
  await vm.create(const VisionDraft(title: 'Other', description: '', targetDate: '2027-01-01'));
  expect(fake.draft!.title, 'Learn');
  pending.complete(fake.current);
  await request;
  expect(container.read(createVisionStateProvider).vision, fake.current);
  expect(
    container.read(routerProvider).routeInformationProvider.value.uri.path,
    '/visions/vision-1/review',
  );
}

Future<void> _errors() async {
  final fake = FakeVisionRepository()
    ..failure = const ApiException('Target date must be today or later.');
  final container = await visionContainer(fake);
  final subscription = container.listen(createVisionStateProvider, (_, _) {});
  addTearDown(subscription.close);
  final vm = container.read(createVisionViewModelProvider);
  await vm.create(draft);
  expect(container.read(createVisionStateProvider).error, 'Target date must be today or later.');
  fake.failure = StateError('private server detail');
  await vm.create(draft);
  expect(
    container.read(createVisionStateProvider).error,
    'Something went wrong. Please try again.',
  );
  expect(container.read(createVisionStateProvider).isLoading, isFalse);
}

Future<void> _dispose() async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..creating = () => pending.future;
  final container = await visionContainer(fake);
  final subscription = container.listen(createVisionStateProvider, (_, _) {});
  final request = container.read(createVisionViewModelProvider).create(draft);
  subscription.close();
  await container.pump();
  pending.complete(fake.current);
  await request;
  expect(container.read(routerProvider).routeInformationProvider.value.uri.path, '/');
}
