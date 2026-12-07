import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

const _longActivity = 'Read a chapter and write one kind sentence about it';

void main() {
  testWidgets('review gives long activity titles room at narrow width and large text', _layout);
  testWidgets('edit remains usable with large text, keyboard and validation error', _dialog);
}

void _phone(WidgetTester tester, {bool keyboard = false}) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  if (keyboard) tester.view.viewInsets = const FakeViewPadding(bottom: 200);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _review(WidgetTester tester, FakeVisionRepository fake) async {
  await pumpT6(tester, fake);
  await openPlanReview(tester);
  expect(find.text('Feasibility: 80/100'), findsOneWidget);
}

Future<void> _expand(WidgetTester tester) async {
  await tapT7(tester, find.text('Week 1'));
  await tapT7(tester, find.text('Start'));
}

Vision _longPlan() => Vision.fromJson({
  ...visionJson,
  'missions': [
    {
      ...missionJson,
      'tasks': [
        {
          ...taskJson,
          'activities': [
            {...activityJson, 'title': _longActivity},
          ],
        },
      ],
    },
  ],
});

Future<void> _layout(WidgetTester tester) async {
  await _review(tester, FakeVisionRepository()..current = _longPlan());
  _phone(tester);
  await tester.pumpAndSettle();
  await _expand(tester);
  await tester.ensureVisible(find.text(_longActivity));
  expect(tester.getSize(find.text(_longActivity)).width, greaterThanOrEqualTo(160));
  expect(find.byTooltip('Edit $_longActivity'), findsOneWidget);
  expect(find.byTooltip('Delete $_longActivity'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _dialog(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _review(tester, fake);
  await _expand(tester);
  await tapT7(tester, find.byTooltip('Edit Read'));
  _phone(tester, keyboard: true);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, '31');
  await tapT7(tester, find.text('SAVE'));
  expect(find.text('Choose 5–30 minutes.'), findsOneWidget);
  expect(fake.updated, isEmpty);
  await tapT7(tester, find.text('Cancel'));
  expect(find.byType(AlertDialog), findsNothing);
  expect(tester.takeException(), isNull);
}
