import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/routing/app_router.dart';
import 'package:wish_bottle/features/auth/presentation/auth_state.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_home_repository.dart';
import 'helpers/fake_profile_repository.dart';
import 'helpers/fixtures.dart';

void main() {
  testWidgets(
    'login requires email and password without calling repository',
    _validation,
  );
  testWidgets('login shows API errors', _apiError);
  testWidgets(
    'register validates then signs in; logout returns to login',
    _register,
  );
  testWidgets(
    'stored session opens shell and expiry redirects to login',
    _restore,
  );
  test(
    'redirect guards protected routes and permits both auth routes',
    _redirect,
  );
}

Future<void> _pump(WidgetTester tester, FakeAuthRepository fake) async {
  late WidgetRef appRef;
  final profile = FakeProfileRepository(
    onSignedOut: () => appRef.read(authViewModelProvider).sessionExpired(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(fake),
        homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
      child: Consumer(
        builder: (context, ref, child) {
          appRef = ref;
          return const App();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _validation(WidgetTester tester) async {
  final fake = FakeAuthRepository();
  await _pump(tester, fake);
  await tester.tap(find.widgetWithText(FilledButton, 'LOG IN'));
  await tester.pumpAndSettle();
  expect(find.text('Enter your email.'), findsOneWidget);
  expect(find.text('Enter your password.'), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).first, 'invalid');
  await tester.tap(find.widgetWithText(FilledButton, 'LOG IN'));
  await tester.pumpAndSettle();
  expect(find.text('Enter a valid email address.'), findsOneWidget);
  expect(fake.loginCalls, 0);
}

Future<void> _apiError(WidgetTester tester) async {
  final fake = FakeAuthRepository()
    ..failure = const ApiException('invalid email or password');
  await _pump(tester, fake);
  await tester.enterText(find.byType(TextFormField).first, 'kind@example.com');
  await tester.enterText(find.byType(TextFormField).last, 'incorrect');
  await tester.tap(find.widgetWithText(FilledButton, 'LOG IN'));
  await tester.pumpAndSettle();
  expect(find.text('invalid email or password'), findsOneWidget);
  expect(fake.loginCalls, 1);
}

Future<void> _register(WidgetTester tester) async {
  final fake = FakeAuthRepository();
  await _pump(tester, fake);
  await tester.tap(find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'CREATE ACCOUNT'));
  await tester.pumpAndSettle();
  expect(find.text('Enter your name.'), findsOneWidget);
  expect(find.text('Use at least 8 characters.'), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'Kind');
  await tester.enterText(find.byType(TextFormField).at(1), 'kind@example.com');
  await tester.enterText(find.byType(TextFormField).at(2), 'password');
  await tester.tap(find.widgetWithText(FilledButton, 'CREATE ACCOUNT'));
  await tester.pumpAndSettle();
  expect(fake.registerCalls, 1);
  expect(find.text('Your bottles'), findsOneWidget);
  await _openProfileLogout(tester);
  await tester.tap(find.text('LOG OUT'));
  await tester.pumpAndSettle();
  expect(find.text('Welcome back'), findsOneWidget);
}

Future<void> _restore(WidgetTester tester) async {
  await _pump(tester, FakeAuthRepository()..restoredUser = testUser);
  await _openProfileLogout(tester);
  expect(find.text('LOG OUT'), findsOneWidget);
  final container = ProviderScope.containerOf(tester.element(find.byType(App)));
  container.read(authViewModelProvider).sessionExpired();
  await tester.pumpAndSettle();
  expect(find.text('Welcome back'), findsOneWidget);
}

Future<void> _openProfileLogout(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Profile'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text('LOG OUT'),
    180,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(find.text('LOG OUT'));
  await tester.pumpAndSettle();
}

void _redirect() {
  expect(authRedirect(AuthStatus.signedOut, '/'), '/login');
  expect(authRedirect(AuthStatus.signedOut, '/private'), '/login');
  expect(authRedirect(AuthStatus.signedOut, '/login'), isNull);
  expect(authRedirect(AuthStatus.signedOut, '/register'), isNull);
  expect(authRedirect(AuthStatus.signedIn, '/login'), '/');
  expect(authRedirect(AuthStatus.signedIn, '/register'), '/');
  expect(authRedirect(AuthStatus.signedIn, '/'), isNull);
  expect(authRedirect(AuthStatus.restoring, '/'), '/loading');
  expect(authRedirect(AuthStatus.restoring, '/loading'), isNull);
}
