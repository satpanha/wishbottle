import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/auth/presentation/auth_state.dart';
import 'package:wish_bottle/features/profile/presentation/views/profile_view.dart';
import 'package:wish_bottle/features/profile/presentation/badge_catalog.dart';

import '../helpers/memory_token_storage.dart';
import '../helpers/profile_api.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/t7_widget_app.dart';
import '../helpers/fake_reminder_dependencies.dart';

void main() {
  testWidgets('Home and Profile share live completion progress without a manual reload', _progress);
  testWidgets('Profile refresh also updates the Home header without a Home reload', _refreshHome);
  testWidgets('Profile logout clears secure storage and session and returns to Login', _logout);
  testWidgets('new badges share the existing combined celebration dialog', _celebration);
  testWidgets('two new badges show their titles and shared catalog icons together', _twoBadges);
  testWidgets('no new badges leaves no empty badge section in the celebration', _noBadges);
  testWidgets('a badge alone celebrates with the default icon for an unknown code', _badgeOnly);
}

Future<MemoryTokenStorage> _pump(WidgetTester tester, ProfileApi api) async {
  final storage = MemoryTokenStorage()..token = 'test-token';
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = StubAdapter(api.respond);
  addTearDown(dio.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        tokenStorageProvider.overrideWithValue(storage),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return storage;
}

Future<void> _progress(WidgetTester tester) async {
  await _pump(tester, ProfileApi());
  await tapT7(tester, find.byTooltip('Profile'));
  expect(find.text('10 / 100 XP'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Back'));
  await tapT7(tester, find.byTooltip('Complete Read'));
  await tapT7(tester, find.text('Skip'));
  await tapT7(tester, find.text('Keep going'));
  await showHomeTop(tester);
  expect(find.text('Level 3'), findsOneWidget);
  expect(find.text('4-day streak'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Profile'));
  expect(find.text('35 / 100 XP'), findsOneWidget);
  expect(find.text('Level 3'), findsOneWidget);
  expect(find.text('Current streak'), findsOneWidget);
  expect(find.text('4 days'), findsOneWidget);
}

Future<void> _refreshHome(WidgetTester tester) async {
  final api = ProfileApi();
  await _pump(tester, api);
  await tapT7(tester, find.byTooltip('Profile'));
  final loads = api.requests.where((request) => request.path == '/today').length;
  api.me = {...api.me, 'level': 4, 'xp': 335, 'xpIntoLevel': 35, 'currentStreak': 5};
  await tester.drag(
    find.descendant(of: find.byType(ProfileView), matching: find.byType(ListView)),
    const Offset(0, 500),
  );
  await tester.pumpAndSettle();
  expect(find.text('Level 4'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Back'));
  expect(find.text('Level 4'), findsOneWidget);
  expect(find.text('5-day streak'), findsOneWidget);
  expect(api.requests.where((request) => request.path == '/today'), hasLength(loads));
}

Future<void> _logout(WidgetTester tester) async {
  final storage = await _pump(tester, ProfileApi());
  await tapT7(tester, find.byTooltip('Profile'));
  await tapT7(tester, find.text('LOG OUT'));
  expect(storage.token, isNull);
  expect(find.text('Welcome back'), findsOneWidget);
  final container = ProviderScope.containerOf(tester.element(find.byType(App)), listen: false);
  expect(container.read(authStateProvider).status, AuthStatus.signedOut);
  expect(container.read(authStateProvider).user, isNull);
}

Future<void> _celebration(WidgetTester tester) async {
  await _pump(tester, ProfileApi());
  await tapT7(tester, find.byTooltip('Complete Read'));
  await tapT7(tester, find.text('Skip'));
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.textContaining('A Future Badge'), findsOneWidget);
  expect(find.textContaining('Your bottle is full!'), findsOneWidget);
  expect(find.textContaining('You reached level 3!'), findsOneWidget);
}

Future<void> _showCelebration(WidgetTester tester, ProfileApi api) async {
  await _pump(tester, api);
  await tapT7(tester, find.byTooltip('Complete Read'));
  await tapT7(tester, find.text('Skip'));
}

Future<void> _twoBadges(WidgetTester tester) async {
  final api = ProfileApi();
  api.completion['newBadges'] = [
    {'code': 'first_ball', 'title': 'First Ball'},
    {'code': 'streak_3', 'title': '3-Day Streak'},
  ];
  await _showCelebration(tester, api);
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.text('New badges'), findsOneWidget);
  for (final code in ['first_ball', 'streak_3']) {
    final definition = badgeCatalog[code]!;
    expect(find.text(definition.title), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.byIcon(definition.icon)),
      findsOneWidget,
    );
  }
}

Future<void> _noBadges(WidgetTester tester) async {
  final api = ProfileApi()..completion['newBadges'] = <Object>[];
  await _showCelebration(tester, api);
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.textContaining('Your bottle is full!'), findsOneWidget);
  expect(find.textContaining('You reached level 3!'), findsOneWidget);
  expect(find.text('New badges'), findsNothing);
  expect(find.byKey(const ValueKey('new-badges')), findsNothing);
}

Future<void> _badgeOnly(WidgetTester tester) async {
  await _showCelebration(tester, _badgeOnlyApi());
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.text('A Future Badge'), findsOneWidget);
  expect(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byIcon(Icons.emoji_events_outlined),
    ),
    findsOneWidget,
  );
}

ProfileApi _badgeOnlyApi() {
  final api = ProfileApi();
  api.completion['user'] = {
    'xp': 35,
    'level': 1,
    'leveledUp': false,
    'currentStreak': 1,
    'longestStreak': 1,
  };
  api.completion['bottle'] = {
    'visionId': 'vision-1',
    'balls': 1,
    'capacity': 2,
    'isFull': false,
    'justFilled': false,
  };
  return api;
}
