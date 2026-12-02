import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';

import 'fake_auth_repository.dart';
import 'fake_home_repository.dart';
import 'fake_vision_repository.dart';
import 'fixtures.dart';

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
        visionRepositoryProvider.overrideWithValue(vision),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}
