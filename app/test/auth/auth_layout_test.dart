import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/widgets/bottle_art.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_home_repository.dart';
import '../helpers/fake_profile_repository.dart';

void main() {
  testWidgets(
    'Login and Sign-up share the mascot frame and outlined switch',
    _sharedFrame,
  );
  testWidgets(
    'auth forms remain scrollable at 320px, 2x text, with keyboard open',
    _smallKeyboard,
  );
  testWidgets(
    'Login and Sign-up actions sit at the mock footer',
    _footerPosition,
  );
  testWidgets('secondary auth actions use uppercase labels', _uppercaseSwitch);
}

Future<void> _pumpAuth(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _sharedFrame(WidgetTester tester) async {
  await _pumpAuth(tester, FakeAuthRepository());
  _expectLogin(tester);
  await tester.tap(find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.pumpAndSettle();
  await _expectSignup(tester);
}

void _expectLogin(WidgetTester tester) {
  expect(find.byType(BottleArt), findsOneWidget);
  expect(find.byType(OutlinedButton), findsOneWidget);
  final email = find.descendant(
    of: find.byType(TextFormField).first,
    matching: find.byType(TextField),
  );
  expect(tester.widget<TextField>(email).autofillHints, [AutofillHints.email]);
  final loginPassword = find.descendant(
    of: find.byType(TextFormField).last,
    matching: find.byType(TextField),
  );
  expect(tester.widget<TextField>(loginPassword).obscureText, isTrue);
}

Future<void> _expectSignup(WidgetTester tester) async {
  await _expectSignupFields(tester);
  _expectSignupPassword(tester);
  expect(tester.takeException(), isNull);
}

Future<void> _expectSignupFields(WidgetTester tester) async {
  expect(find.byType(BottleArt), findsOneWidget);
  await tester.scrollUntilVisible(
    find.byType(OutlinedButton),
    160,
    scrollable: find.byType(Scrollable).first,
  );
  expect(find.byType(OutlinedButton), findsOneWidget);
  expect(find.byType(TextFormField), findsNWidgets(3));
}

void _expectSignupPassword(WidgetTester tester) {
  final password = find.descendant(
    of: find.byType(TextFormField).last,
    matching: find.byType(TextField),
  );
  expect(tester.widget<TextField>(password).obscureText, isTrue);
  expect(tester.widget<TextField>(password).autofillHints, [
    AutofillHints.newPassword,
  ]);
}

Future<void> _smallKeyboard(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = const FakeViewPadding(bottom: 220);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  _resetViewport(tester);
  await _pumpAuth(tester, FakeAuthRepository());
  await _scrollTo(tester, find.text('LOG IN'));
  expect(find.byType(BottleArt), findsOneWidget);
  await _scrollTo(tester, find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.tap(find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.pumpAndSettle();
  await _scrollTo(tester, find.text('CREATE ACCOUNT'));
  expect(find.byType(TextFormField), findsNWidgets(3));
  expect(tester.takeException(), isNull);
}

Future<void> _footerPosition(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await _pumpAuth(tester, FakeAuthRepository());
  _expectFooterAt(tester, 844);
  await tester.tap(find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.pumpAndSettle();
  _expectFooterAt(tester, 844);
}

Future<void> _uppercaseSwitch(WidgetTester tester) async {
  await _pumpAuth(tester, FakeAuthRepository());
  expect(find.text('NEW HERE? CREATE AN ACCOUNT'), findsOneWidget);
  await tester.tap(find.text('NEW HERE? CREATE AN ACCOUNT'));
  await tester.pumpAndSettle();
  expect(find.text('I ALREADY HAVE AN ACCOUNT'), findsOneWidget);
}

void _expectFooterAt(WidgetTester tester, double screenHeight) {
  final footerBottom = tester.getBottomRight(find.byType(OutlinedButton)).dy;
  expect(footerBottom, closeTo(screenHeight - 36, 1));
}

void _resetViewport(WidgetTester tester) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _scrollTo(WidgetTester tester, Finder target) => tester
    .scrollUntilVisible(target, 120, scrollable: find.byType(Scrollable).first);
