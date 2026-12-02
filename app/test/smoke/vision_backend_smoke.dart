import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_draft.dart';

import '../helpers/memory_token_storage.dart';

void main() {
  test('real backend: register, home, create, review, edit and delete every level', _flow);
}

Future<void> _flow() async {
  final container = await _session();
  final vision = await _create(container);
  await _home(container, 12, 2);
  final subscription = container.listen(visionStateProvider(vision.id), (_, _) {});
  addTearDown(subscription.close);
  await _loaded(container, vision.id);
  await _edit(container, vision);
  await _delete(container, vision.id);
  await _home(container, 6, 0);
  final remaining = container.read(visionStateProvider(vision.id)).vision!;
  await container.read(visionViewModelProvider(vision.id)).delete(PlanEntry.vision(remaining));
  await _home(container, 0, 0);
}

Future<ProviderContainer> _session() async {
  final container = ProviderContainer(
    overrides: [tokenStorageProvider.overrideWithValue(MemoryTokenStorage())],
  );
  addTearDown(container.dispose);
  container.read(authStateProvider);
  await Future<void>.delayed(Duration.zero);
  await container
      .read(authViewModelProvider)
      .register(
        't6-native-${DateTime.now().microsecondsSinceEpoch}@example.com',
        't6-test-password',
        'T6 Smoke',
      );
  expect(container.read(authStateProvider).user, isNotNull);
  return container;
}

Future<Vision> _create(ProviderContainer container) async {
  final subscription = container.listen(createVisionStateProvider, (_, _) {});
  addTearDown(subscription.close);
  final date = DateTime.now().add(const Duration(days: 30)).toIso8601String().substring(0, 10);
  await container
      .read(createVisionViewModelProvider)
      .create(
        VisionDraft(title: 'Learn basic English', description: 'Small steps', targetDate: date),
      );
  final result = container.read(createVisionStateProvider);
  expect(result.error, isNull);
  expect(result.vision!.bottle.capacity, 12);
  expect(result.vision!.description, 'Small steps');
  return result.vision!;
}

Future<void> _loaded(ProviderContainer container, String id) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!container.read(visionStateProvider(id)).isLoading) break;
  }
  expect(container.read(visionStateProvider(id)).error, isNull);
  expect(container.read(visionStateProvider(id)).vision, isNotNull);
}

Future<void> _edit(ProviderContainer container, Vision vision) async {
  final mission = vision.missions.first;
  final task = mission.tasks.first;
  final entries = [
    PlanEntry.vision(vision),
    PlanEntry.mission(mission),
    PlanEntry.task(task),
    PlanEntry.activity(task.activities.first),
  ];
  for (final entry in entries) {
    await container
        .read(visionViewModelProvider(vision.id))
        .update(entry.copyWith(title: 'A kind step'));
    expect(container.read(visionStateProvider(vision.id)).error, isNull);
  }
  final saved = await container.read(visionRepositoryProvider).load(vision.id);
  expect(saved.title, 'A kind step');
  expect(saved.missions.first.title, 'A kind step');
  expect(saved.missions.first.tasks.first.title, 'A kind step');
  expect(saved.missions.first.tasks.first.activities.first.title, 'A kind step');
}

Future<void> _delete(ProviderContainer container, String id) async {
  final vision = container.read(visionStateProvider(id)).vision!;
  final mission = vision.missions.first;
  final task = mission.tasks.first;
  final entries = [
    PlanEntry.activity(task.activities.first),
    PlanEntry.task(task),
    PlanEntry.mission(mission),
  ];
  final capacities = [11, 10, 6];
  for (var index = 0; index < entries.length; index++) {
    await container.read(visionViewModelProvider(id)).delete(entries[index]);
    expect(container.read(visionStateProvider(id)).error, isNull);
    expect(container.read(visionStateProvider(id)).vision!.bottle.capacity, capacities[index]);
  }
}

Future<void> _home(ProviderContainer container, int capacity, int totalToday) async {
  final subscription = container.listen(homeStateProvider, (_, _) {});
  final snapshot = await container.read(homeViewModelProvider).future;
  expect(snapshot.visions.fold<int>(0, (sum, vision) => sum + vision.bottle.capacity), capacity);
  expect(snapshot.user.level, 1);
  expect(snapshot.user.currentStreak, 0);
  expect(snapshot.today.totalToday, totalToday);
  subscription.close();
  await container.pump();
}
