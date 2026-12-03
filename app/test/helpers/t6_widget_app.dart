import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';

import 'fake_auth_repository.dart';
import 'fake_home_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_vision_repository.dart';
import 'fixtures.dart';
import 't7_widget_app.dart';

Future<void> pumpT6(
  WidgetTester tester,
  FakeVisionRepository vision, {
  FakeHomeRepository? home,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
        homeRepositoryProvider.overrideWithValue(home ?? FakeHomeRepository()),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        visionRepositoryProvider.overrideWithValue(vision),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openPlanReview(WidgetTester tester) async {
  await tapT7(tester, find.text('Learn').first);
  await tapT7(tester, find.text('Edit plan'));
}
