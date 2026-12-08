import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/home/presentation/widgets/home_header.dart';
import 'package:wish_bottle/features/home/presentation/widgets/first_bottle_card.dart';
import 'package:wish_bottle/core/widgets/app_pill.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/fixtures.dart';
import '../helpers/t7_widget_app.dart';
import '../theme/theme_harness.dart';

void main() {
  testWidgets('home shows level, streak, bottles and today activities', _home);
  testWidgets(
    'home shows kind empty states and recovers from loading error',
    _emptyAndError,
  );
  testWidgets('home and review fit a narrow phone', _phone);
  testWidgets('Home shows real XP and empty hero opens creation', _hero);
  testWidgets('empty Home start node opens creation', _startHere);
  testWidgets(
    'header and first bottle fit large text and a long name',
    _largeHeader,
  );
  testWidgets('stat pills keep compact intrinsic widths', _compactPills);
  testWidgets(
    'Home actions remain reachable without its top bar',
    _homeActions,
  );
}

Future<void> _compactPills(WidgetTester tester) async {
  await pumpThemedWidget(tester, HomeHeader(user: testUser));
  for (final element in find.byType(AppPill).evaluate()) {
    expect(tester.getSize(find.byWidget(element.widget)).width, lessThan(400));
  }
}

Future<void> _hero(WidgetTester tester) async {
  final home = FakeHomeRepository();
  home.current = home.current.copyWith(visions: []);
  await pumpT6(tester, FakeVisionRepository(), home: home);
  expect(find.text('${testUser.xp} XP'), findsOneWidget);
  expect(find.text('Your first bottle'), findsOneWidget);
  expect(find.text('Sat Panha'), findsNothing);
  await tapT7(tester, find.text('MAKE A WISH'));
  expect(find.text('Create vision'), findsOneWidget);
}

Future<void> _home(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  expect(find.text('Level 2'), findsOneWidget);
  expect(find.text('3-day streak'), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
  await tester.scrollUntilVisible(
    find.text('Read'),
    150,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.text('Read'), findsOneWidget);
  expect(find.text('0 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(find.byType(CustomPaint), findsWidgets);
}

Future<void> _homeActions(WidgetTester tester) async {
  final empty = FakeHomeRepository()
    ..current = FakeHomeRepository().current.copyWith(visions: []);
  await pumpT6(tester, FakeVisionRepository(), home: empty);
  expect(find.text('MAKE A WISH'), findsOneWidget);
  await tapT7(tester, find.text('MAKE A WISH'));
  expect(find.text('Create vision'), findsOneWidget);
  await pumpT6(tester, FakeVisionRepository());
  expect(find.byType(AppBar), findsNothing);
  await tapT7(tester, find.byTooltip('Visions'));
  expect(find.text('CREATE VISION'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Profile'));
  await tester.scrollUntilVisible(
    find.text('LOG OUT'),
    180,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.text('LOG OUT'), findsOneWidget);
}

Future<void> _startHere(WidgetTester tester) async {
  final home = FakeHomeRepository();
  home.current = home.current.copyWith(visions: []);
  await pumpT6(tester, FakeVisionRepository(), home: home);
  await tapT7(tester, find.byTooltip('Start here'));
  expect(find.text('Create vision'), findsOneWidget);
}

Future<void> _largeHeader(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final user = User.fromJson({
    ...userJson,
    'name': 'A person with a long display name that wraps',
  });
  await pumpThemedWidget(tester, _largeFrame(user));
  expect(find.text('One small step at a time, ${user.name}.'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Widget _largeFrame(User user) => MediaQuery(
  data: const MediaQueryData(textScaler: TextScaler.linear(2)),
  child: SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          HomeHeader(user: user),
          FirstBottleCard(onCreate: () {}),
        ],
      ),
    ),
  ),
);

Future<void> _emptyAndError(WidgetTester tester) async {
  final home = FakeHomeRepository()..failure = StateError('private');
  await pumpT6(tester, FakeVisionRepository(), home: home);
  expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  home.failure = null;
  home.current = home.current.copyWith(
    visions: [],
    today: TodayResult(
      date: '2026-12-01',
      completedToday: 0,
      totalToday: 0,
      items: [],
    ),
  );
  await tester.tap(find.text('Try again'));
  await tester.pumpAndSettle();
  expect(
    find.textContaining('Your first bottle starts with a wish.'),
    findsOneWidget,
  );
  expect(
    find.textContaining('There is nothing waiting today.'),
    findsOneWidget,
  );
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
