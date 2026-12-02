import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';

import 'completion_api.dart';
import 'fake_auth_repository.dart';
import 'fixtures.dart';
import 'stub_adapter.dart';

Future<CompletionApi> pumpT7(WidgetTester tester) async {
  final api = CompletionApi();
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = StubAdapter(api.respond);
  addTearDown(dio.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()..restoredUser = testUser),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tapT7(tester, find.text('Learn').first);
  await tapT7(tester, find.text('View bottle'));
  return api;
}

Future<void> tapT7(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 150, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> completeT7(WidgetTester tester) => tapT7(tester, find.byTooltip('Complete Read'));
