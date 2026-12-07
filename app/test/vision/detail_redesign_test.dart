import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/widgets/ball_drop_bottle.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('detail keeps the bottle visible before long real content at 2x', _bottle);
}

Future<void> _bottle(WidgetTester tester) async {
  final fake = FakeVisionRepository()
    ..current = Vision.fromJson({...visionJson, 'description': 'A kind next step. ' * 80});
  await pumpT6(tester, fake);
  await tapT7(tester, find.text('Learn').first);
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpAndSettle();
  final rect = tester.getRect(find.byType(BallDropBottle));
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(568));
  expect(find.text('0 / 1 balls'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Complete Read'));
  expect(tester.takeException(), isNull);
}
