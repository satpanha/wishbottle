import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/features/profile/presentation/views/profile_view.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fixtures.dart';
import '../redesign/layout_test_helpers.dart';
import '../redesign/runtime_helpers.dart';

void main() {
  setUpAll(loadBundledNunito);
  testWidgets(
    'badge titles, earned dates and locked status fit at narrow 2x text',
    _layout,
  );
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'three round badge columns at ${width}px',
      (tester) => _columns(tester, width),
    );
  }
  testWidgets('large text reduces badge columns', _largeColumns);
  testWidgets(
    'TalkBack reads each badge title and earned or locked state once',
    _semantics,
  );
}

Future<void> _columns(WidgetTester tester, double width) async {
  setPhone(tester, width: width);
  await _pumpProfile(tester, FakeProfileRepository());
  await _revealBadges(tester);
  expect(find.text('Badges'), findsOneWidget);
  final first = tester.getTopLeft(_badge('first_ball'));
  for (final code in ['first_ball', 'streak_3', 'streak_7']) {
    final tile = _badge(code);
    expect(tester.getTopLeft(tile).dy, first.dy);
    _expectCircle(tester, code);
  }
  expect(
    tester.getTopLeft(_badge('streak_7')).dx,
    greaterThan(tester.getTopLeft(_badge('streak_3')).dx),
  );
  expect(tester.getTopLeft(_badge('bottle_full')).dy, greaterThan(first.dy));
  _expectBadgeWords(tester);
  expect(tester.takeException(), isNull);
}

Finder _badge(String code) => find.byKey(ValueKey('badge-$code'));

void _expectCircle(WidgetTester tester, String code) {
  final circle = find.byKey(ValueKey('badge-circle-$code'));
  final decoration =
      tester.widget<Container>(circle).decoration! as BoxDecoration;
  expect(decoration.shape, BoxShape.circle);
  expect(tester.getSize(circle), const Size(64, 64));
}

Future<void> _revealBadges(WidgetTester tester) => tester.scrollUntilVisible(
  _badge('first_ball'),
  180,
  scrollable: find.byType(Scrollable).first,
);

Future<void> _largeColumns(WidgetTester tester) async {
  setPhone(tester, scale: 2);
  await _pumpProfile(tester, FakeProfileRepository());
  await _revealBadges(tester);
  expect(
    tester.getTopLeft(_badge('streak_3')).dy,
    tester.getTopLeft(_badge('first_ball')).dy,
  );
  expect(
    tester.getTopLeft(_badge('streak_7')).dy,
    greaterThan(tester.getTopLeft(_badge('first_ball')).dy),
  );
  for (final label in ['First Ball', '3-Day Streak', '7-Day Streak']) {
    expectWordsWhole(tester, label);
  }
  expect(tester.takeException(), isNull);
}

Future<void> _semantics(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    setPhone(tester);
    await _pumpProfile(tester, FakeProfileRepository());
    await _revealBadges(tester);
    _expectBadgeSemantics(tester);
  } finally {
    semantics.dispose();
  }
}

void _expectBadgeSemantics(WidgetTester tester) {
  expect(
    find.bySemanticsLabel('First Ball, Earned 2026-12-01'),
    findsOneWidget,
  );
  expect(find.bySemanticsLabel('3-Day Streak, Locked'), findsOneWidget);
  expect(tester.getSemantics(_badge('first_ball')).childrenCount, 0);
  expect(tester.getSemantics(_badge('streak_3')).childrenCount, 0);
}

Future<void> _layout(WidgetTester tester) async {
  await _pumpLongProfile(tester);
  await _expectLongBadge(tester);
}

Future<void> _pumpLongProfile(WidgetTester tester) async {
  final fake = FakeProfileRepository()
    ..user = User.fromJson({
      ...userJson,
      'badges': [
        badgeJson,
        {
          ...badgeJson,
          'code': 'long_title',
          'title': 'A very long unknown badge',
        },
      ],
    });
  setPhone(tester, width: 320, height: 568, scale: 2);
  await _pumpProfile(tester, fake);
}

Future<void> _pumpProfile(
  WidgetTester tester,
  FakeProfileRepository fake,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(fake),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository()..restoredUser = testUser,
        ),
      ],
      child: MaterialApp(theme: appTheme(), home: const ProfileView()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _expectLongBadge(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('A very long unknown badge'),
    180,
    scrollable: find.byType(Scrollable).first,
  );
  expectWordsWhole(tester, 'A very long unknown badge');
  _expectBadgeWords(tester);
  expectBesideOrBelow(tester, _badge('first_ball'), _badge('streak_3'), true);
  expect(find.text('A very long unknown badge'), findsOneWidget);
  expect(find.text('Earned 2026-12-01'), findsNWidgets(2));
  expect(find.text('Locked'), findsNWidgets(5));
  expect(tester.takeException(), isNull);
}

void _expectBadgeWords(WidgetTester tester) {
  for (final label in [
    'First Ball',
    '3-Day Streak',
    '7-Day Streak',
    'Bottle Full',
    'Level 5',
    'Reflector',
  ]) {
    expectWordsWhole(tester, label);
  }
}
