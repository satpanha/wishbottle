import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/home/presentation/widgets/bottle_list.dart';
import 'package:wish_bottle/features/home/presentation/widgets/today_list.dart';
import 'package:wish_bottle/features/vision/domain/vision_summary.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';

import '../helpers/fixtures.dart';
import '../theme/theme_harness.dart';

void main() {
  testWidgets('bottle cards grow for large text without overflow', _bottles);
  testWidgets('Today keeps actual date, counts, titles and completion action', _today);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _large(Widget child) => MediaQuery(
  data: const MediaQueryData(textScaler: TextScaler.linear(2)),
  child: SingleChildScrollView(child: child),
);

Future<void> _bottles(WidgetTester tester) async {
  _phone(tester);
  final vision = VisionSummary.fromJson({
    ...visionJson,
    'title': 'A long wish with many small steps',
  });
  await pumpThemedWidget(tester, _large(BottleList(visions: [vision])));
  expect(find.text(vision.title), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _today(WidgetTester tester) async {
  _phone(tester);
  await pumpThemedWidget(tester, _large(TodayList(today: TodayResult.fromJson(todayJson))));
  expect(find.text('0 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(find.text('Read'), findsOneWidget);
  expect(find.byTooltip('Complete Read'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
