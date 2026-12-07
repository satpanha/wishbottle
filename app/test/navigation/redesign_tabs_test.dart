import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/features/vision/presentation/views/create_vision_view.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('tabs navigate with real Visions data and selected state', _tabs);
  testWidgets(
    'Visions recovers from error and empty state offers creation',
    _empty,
  );
  testWidgets('Visions fits a narrow phone with large text', _narrow);
}

AppTab _selected(WidgetTester tester) =>
    tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current;

Future<void> _tabs(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  expect(_selected(tester), AppTab.home);
  await tapT7(tester, find.byTooltip('Visions'));
  expect(_selected(tester), AppTab.visions);
  expect(find.text('Your visions'), findsOneWidget);
  expect(find.text('Learn'), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Profile'));
  expect(_selected(tester), AppTab.profile);
  await tapT7(tester, find.byTooltip('Home'));
  expect(_selected(tester), AppTab.home);
  await tapT7(tester, find.byTooltip('Visions'));
  await tapT7(tester, find.text('Learn'));
  expect(find.text('Vision detail'), findsOneWidget);
}

Future<void> _empty(WidgetTester tester) async {
  final home = FakeHomeRepository()..failure = StateError('private');
  await pumpT6(tester, FakeVisionRepository(), home: home);
  await tapT7(tester, find.byTooltip('Visions'));
  expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  home.failure = null;
  home.current = home.current.copyWith(visions: []);
  await tapT7(tester, find.text('Try again'));
  expect(find.text('Your next bottle starts with a wish.'), findsOneWidget);
  await tapT7(tester, find.text('CREATE VISION'));
  expect(find.byType(CreateVisionView), findsOneWidget);
}

Future<void> _narrow(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  await tapT7(tester, find.byTooltip('Visions'));
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpAndSettle();
  expect(find.text('Learn'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
