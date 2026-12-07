import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import '../helpers/fake_achievement_sharing.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/vision_test_container.dart';

void main() {
  test('full bottle shares captured PNG plus server text', () => _share(true));
  test('text-only fallback skips PNG and tells user text was copied', () => _share(false));
  test('non-full bottle cannot request achievement data', _notFull);
  test(
    'PNG rendering failure is safe, resets progress, and allows retry',
    () => _failure(true),
  );
  test(
    'share plugin failure is safe, resets progress, and allows retry',
    () => _failure(false),
  );
}

Future<ProviderContainer> _setup(
  FakeVisionRepository repo,
  FakeAchievementSharing sharing,
) async {
  final c = ProviderContainer(
    overrides: [
      visionRepositoryProvider.overrideWithValue(repo),
      achievementSharingProvider.overrideWithValue(sharing),
    ],
  );
  addTearDown(c.dispose);
  final sub = c.listen(visionStateProvider('vision-1'), (_, _) {});
  addTearDown(sub.close);
  await settleProviders();
  return c;
}

Future<void> _share(bool images) async {
  final fake = FakeVisionRepository()
    ..current = Vision.fromJson({
      ...visionJson,
      'bottle': {'color': '#7772b5', 'balls': 1, 'capacity': 1, 'isFull': true},
    });
  final sharing = FakeAchievementSharing()..supportsImages = images;
  final c = await _setup(fake, sharing);
  var captures = 0;
  final png = Uint8List.fromList([137, 80, 78, 71]);
  await c.read(visionViewModelProvider('vision-1')).shareAchievement(() async {
    captures++;
    return png;
  });
  expect(fake.shares, ['vision-1']);
  expect(sharing.texts, ['Server achievement']);
  expect(captures, images ? 1 : 0);
  expect(sharing.images.single, images ? png : isNull);
  if (!images) {
    expect(c.read(visionStateProvider('vision-1')).shareMessage, contains('Text copied'));
  }
}

Future<void> _notFull() async {
  final fake = FakeVisionRepository();
  final c = await _setup(fake, FakeAchievementSharing());
  await c.read(visionViewModelProvider('vision-1')).shareAchievement(() async => Uint8List(0));
  expect(fake.shares, isEmpty);
}

Future<void> _failure(bool render) async {
  final fake = FakeVisionRepository()
    ..current = Vision.fromJson({
      ...visionJson,
      'bottle': {'color': '#7772b5', 'balls': 1, 'capacity': 1, 'isFull': true},
    });
  final sharing = FakeAchievementSharing();
  final c = await _setup(fake, sharing);
  if (!render) sharing.failure = StateError('private plugin detail');
  await c.read(visionViewModelProvider('vision-1')).shareAchievement(() async {
    if (render) throw StateError('private render detail');
    return Uint8List(4);
  });
  final state = c.read(visionStateProvider('vision-1'));
  expect(state.isSharing, isFalse);
  expect(state.shareMessage, 'Unable to share your achievement. Please try again.');
  sharing.failure = null;
  await c.read(visionViewModelProvider('vision-1')).shareAchievement(() async => Uint8List(4));
  expect(sharing.texts, ['Server achievement']);
  expect(c.read(visionStateProvider('vision-1')).shareMessage, isNull);
}
