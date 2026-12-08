import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/widgets/app_card.dart';
import 'package:wish_bottle/core/widgets/bottle_art.dart';
import 'package:wish_bottle/features/vision/domain/vision_summary.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';
import 'layout_test_helpers.dart';
import 'runtime_helpers.dart';

void main() {
  setUpAll(loadBundledNunito);
  for (final width in [320.0, 360.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'cards at ${width}px and ${scale}x text',
        (tester) => _cards(tester, width, scale),
      );
    }
  }
}

Future<void> _cards(WidgetTester tester, double width, double scale) async {
  setPhone(tester, width: width, scale: scale);
  final home = FakeHomeRepository();
  home.current = home.current.copyWith(
    visions: [
      VisionSummary.fromJson({...visionJson, 'title': 'Practice piano daily'}),
    ],
  );
  await pumpT6(tester, FakeVisionRepository(), home: home);
  final stacked = width < 360 || scale > 20 / 14;
  await _streaks(tester, stacked);
  await _vision(tester, stacked);
}

Future<void> _streaks(WidgetTester tester, bool stacked) async {
  await tapT7(tester, find.byTooltip('Profile'));
  final current = find.ancestor(
    of: find.text('Current streak'),
    matching: find.byType(AppCard),
  );
  final longest = find.ancestor(
    of: find.text('Longest streak'),
    matching: find.byType(AppCard),
  );
  expectBesideOrBelow(tester, current, longest, stacked);
  for (final label in [
    '3 days',
    '7 days',
    'Current streak',
    'Longest streak',
  ]) {
    expectWordsWhole(tester, label);
  }
  expect(tester.takeException(), isNull);
}

Future<void> _vision(WidgetTester tester, bool stacked) async {
  await tapT7(tester, find.byTooltip('Visions'));
  expectBesideOrBelow(
    tester,
    find.byType(BottleArt),
    find.text('Practice piano daily'),
    stacked,
  );
  for (final label in [
    'Practice piano daily',
    '0 / 1 balls',
    'Target: 2026-12-31',
    'active',
  ]) {
    expectWordsWhole(tester, label);
  }
  expect(tester.takeException(), isNull);
}
