import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/profile/presentation/views/profile_view.dart';

import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fixtures.dart';

void main() {
  for (final xp in [0, 35, 99]) {
    testWidgets('Profile XP bar shows $xp / 100 XP', (tester) => _xp(tester, xp));
  }
  testWidgets('badges include earned dates, locked badges and an unknown server badge', _badges);
  testWidgets('profile errors offer retry and pull-to-refresh reloads the user', _refresh);
  testWidgets('real grapheme initial and long name fit narrow large text', _identity);
}

Future<void> _pump(WidgetTester tester, FakeProfileRepository fake) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(fake),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
      ],
      child: MaterialApp(theme: appTheme(), home: const ProfileView()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _identity(WidgetTester tester) async {
  final name = '🌿 A kind person with a very long name';
  final fake = FakeProfileRepository()..user = User.fromJson({...userJson, 'name': name});
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await _pump(tester, fake);
  expect(find.text('🌿'), findsOneWidget);
  expect(find.text(name), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _xp(WidgetTester tester, int xp) async {
  final fake = FakeProfileRepository()..user = User.fromJson({...userJson, 'xpIntoLevel': xp});
  await _pump(tester, fake);
  expect(find.text('$xp / 100 XP'), findsOneWidget);
  expect(
    tester.widget<LinearProgressIndicator>(find.byKey(const ValueKey('profile-xp'))).value,
    xp / 100,
  );
  expect(find.text('Kind'), findsOneWidget);
  expect(find.text('Level 2'), findsOneWidget);
  expect(find.text('Current streak'), findsOneWidget);
  expect(find.text('Longest streak'), findsOneWidget);
  expect(find.text('3 days'), findsOneWidget);
  expect(find.text('7 days'), findsOneWidget);
}

Future<void> _badges(WidgetTester tester) async {
  final fake = FakeProfileRepository()
    ..user = User.fromJson({
      ...userJson,
      'badges': [
        badgeJson,
        {...badgeJson, 'code': 'future_badge', 'title': 'A Future Badge'},
      ],
    });
  await _pump(tester, fake);
  _expectBadgeTitles();
  expect(find.text('Earned 2026-12-01'), findsNWidgets(2));
  expect(find.text('Locked'), findsNWidgets(5));
  expect(
    find.descendant(
      of: find.byKey(const ValueKey('badge-future_badge')),
      matching: find.byIcon(Icons.emoji_events_outlined),
    ),
    findsOneWidget,
  );
  expect(tester.takeException(), isNull);
}

void _expectBadgeTitles() {
  for (final title in [
    'First Ball',
    '3-Day Streak',
    '7-Day Streak',
    'Bottle Full',
    'Level 5',
    'Reflector',
    'A Future Badge',
  ]) {
    expect(find.text(title), findsOneWidget);
  }
}

Future<void> _refresh(WidgetTester tester) async {
  final fake = FakeProfileRepository()..failure = StateError('private');
  await _pump(tester, fake);
  expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  fake.failure = null;
  await tester.tap(find.text('Try again'));
  await tester.pumpAndSettle();
  fake.user = User.fromJson({...userJson, 'name': 'Refreshed'});
  await tester.drag(find.byType(ListView).first, const Offset(0, 500));
  await tester.pumpAndSettle();
  expect(find.text('Refreshed'), findsOneWidget);
}
