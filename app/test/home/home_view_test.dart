import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';

void main() {
  testWidgets('home shows level, streak, bottles and today activities', _home);
  testWidgets('home shows kind empty states and recovers from loading error', _emptyAndError);
  testWidgets('home and review fit a narrow phone', _phone);
  testWidgets('bottom navigation opens the visions list', _visionsTab);
}

Future<void> _home(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  expect(find.text('Level 2'), findsOneWidget);
  expect(find.text('3-day streak'), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
  expect(find.text('Read'), findsOneWidget);
  expect(find.text('0 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(find.byType(CustomPaint), findsWidgets);
}

Future<void> _emptyAndError(WidgetTester tester) async {
  final home = FakeHomeRepository()..failure = StateError('private');
  await pumpT6(tester, FakeVisionRepository(), home: home);
  expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  home.failure = null;
  home.current = home.current.copyWith(
    visions: [],
    today: TodayResult(date: '2026-12-01', completedToday: 0, totalToday: 0, items: []),
  );
  await tester.tap(find.text('Try again'));
  await tester.pumpAndSettle();
  expect(find.textContaining('Your first bottle starts with a wish.'), findsOneWidget);
  expect(find.textContaining('There is nothing waiting today.'), findsOneWidget);
}

Future<void> _phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await pumpT6(tester, FakeVisionRepository());
  await openPlanReview(tester);
  await tester.tap(find.text('Week 1'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Start'));
  await tester.tap(find.text('Start'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _visionsTab(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  await tester.tap(find.text('Visions'));
  await tester.pumpAndSettle();
  expect(find.text('Your visions'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
