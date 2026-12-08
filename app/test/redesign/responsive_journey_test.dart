import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';
import 'package:wish_bottle/features/vision/presentation/views/create_vision_view.dart';
import 'package:wish_bottle/features/vision/presentation/views/plan_review_view.dart';
import 'package:wish_bottle/features/vision/presentation/views/vision_detail_view.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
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
  final fake = FakeVisionRepository();
  await pumpT6(tester, fake);
  await tapT7(tester, find.byTooltip('Create vision'));
  expect(find.byType(CreateVisionView), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'Practice piano daily');
  await tester.enterText(find.byType(TextFormField).at(1), 'A real goal for this account');
  await tester.enterText(find.byType(TextFormField).at(2), '2027-03-15');
  await tapT7(tester, find.text('MAKE MY PLAN'));
  expect(find.byType(PlanReviewView), findsOneWidget);
  expect(find.text('Learn'), findsOneWidget);
  await tapT7(tester, find.text('LOOKS GOOD'));
  await tapT7(tester, find.text('Learn').first);
  expect(find.byType(VisionDetailView), findsOneWidget);
  await tapT7(tester, find.byTooltip('Complete Read'));
  expect(find.byType(ReflectionSheet), findsOneWidget);
  await tester.enterText(find.byType(TextFormField), 'I practiced today.');
  await tapT7(tester, find.text('SAVE'));
  expect(fake.reflections, contains(('activity-1', 'I practiced today.')));
  await tapT7(tester, find.text('Keep going'));
  await tester.pageBack();
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  _phone(tester, width: 320, scale: 2);
  await tester.pumpAndSettle();
  await tapT7(tester, find.byTooltip('Profile'));
  expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current, AppTab.profile);
  expect(find.text('Kind'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Visions'));
  expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current, AppTab.visions);
  expect(find.text('Learn'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
