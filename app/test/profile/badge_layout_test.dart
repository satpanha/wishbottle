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

void main() {
  testWidgets(
    'badge titles, earned dates and locked status fit at narrow 2x text',
    _layout,
  );
  testWidgets('two badges share a responsive row at normal text', _columns);
}

Future<void> _columns(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository()..restoredUser = testUser,
        ),
      ],
      child: MaterialApp(theme: appTheme(), home: const ProfileView()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(const ValueKey('badge-first_ball')),
    180,
    scrollable: find.byType(Scrollable).first,
  );
  final first = tester.getTopLeft(
    find.byKey(const ValueKey('badge-first_ball')),
  );
  final second = tester.getTopLeft(
    find.byKey(const ValueKey('badge-streak_3')),
  );
  expect(second.dy, first.dy);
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
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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
  expect(find.text('A very long unknown badge'), findsOneWidget);
  expect(find.text('Earned 2026-12-01'), findsNWidgets(2));
  expect(find.text('Locked'), findsNWidgets(5));
  expect(tester.takeException(), isNull);
}
