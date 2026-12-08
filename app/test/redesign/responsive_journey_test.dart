import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';
import 'package:wish_bottle/features/vision/presentation/views/create_vision_view.dart';
import 'package:wish_bottle/features/vision/presentation/views/plan_review_view.dart';
import 'package:wish_bottle/features/vision/presentation/views/vision_detail_view.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_summary.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';
import 'runtime_helpers.dart';

void main() {
  setUpAll(loadBundledNunito);
  testWidgets('real-data journey stays connected at phone and large text sizes', _journey);
}

void _phone(WidgetTester tester, {required double width, required double scale}) {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _journey(WidgetTester tester) async {
  _phone(tester, width: 390, scale: 1);
  final vision = _journeyVision();
  final fake = FakeVisionRepository()..current = vision;
  await pumpT6(tester, fake, home: _journeyHome(vision));
  await _capture(tester, 'home_390.png');
  await _createAndReview(tester, fake);
  await _completeAndReflect(tester, fake);
  await _checkTabs(tester);
}

Vision _journeyVision() => Vision.fromJson({
  ...visionJson,
  'title': 'Practice piano daily',
  'description': 'A real goal for this account',
  'targetDate': '2027-03-15',
});

FakeHomeRepository _journeyHome(Vision vision) {
  final home = FakeHomeRepository();
  home.current = home.current.copyWith(
    visions: [
      VisionSummary.fromJson({
        ...visionJson,
        'title': vision.title,
        'description': vision.description,
        'targetDate': vision.targetDate,
      }),
    ],
  );
  return home;
}

Future<void> _createAndReview(WidgetTester tester, FakeVisionRepository fake) async {
  await tapT7(tester, find.byTooltip('Create vision'));
  expect(find.byType(CreateVisionView), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'Practice piano daily');
  await tester.enterText(find.byType(TextFormField).at(1), 'A real goal for this account');
  await tester.enterText(find.byType(TextFormField).at(2), '2027-03-15');
  await tapT7(tester, find.text('MAKE MY PLAN'));
  expect(fake.draft?.targetDate, '2027-03-15');
  expect(find.byType(PlanReviewView), findsOneWidget);
  expect(find.text('Practice piano daily'), findsOneWidget);
  await _capture(tester, 'review_390.png');
  await tapT7(tester, find.text('LOOKS GOOD'));
  await tapT7(tester, find.text('Practice piano daily').first);
}

Future<void> _completeAndReflect(WidgetTester tester, FakeVisionRepository fake) async {
  expect(find.byType(VisionDetailView), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Complete Read'));
  expect(find.byType(ReflectionSheet), findsOneWidget);
  await tester.enterText(find.byType(TextFormField), 'I practiced today.');
  await tapT7(tester, find.text('SAVE'));
  expect(fake.reflections, contains(('activity-1', 'I practiced today.')));
  await tapT7(tester, find.text('Keep going'));
  await tester.pageBack();
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _checkTabs(WidgetTester tester) async {
  _phone(tester, width: 320, scale: 2);
  await tester.pumpAndSettle();
  await tapT7(tester, find.byTooltip('Profile'));
  expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current, AppTab.profile);
  expect(find.text('Kind'), findsOneWidget);
  await _capture(tester, 'profile_320_2x.png');
  await tapT7(tester, find.byTooltip('Visions'));
  expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current, AppTab.visions);
  expect(find.text('Practice piano daily'), findsOneWidget);
  await _capture(tester, 'visions_320_2x.png');
  expect(tester.takeException(), isNull);
}

Future<void> _capture(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(Scaffold).first,
    matchesGoldenFile('../../../tasks/screenshots/$name'),
  );
}
