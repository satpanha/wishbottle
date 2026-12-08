import 'dart:async';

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
  final api = await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  return api;
}

Future<CompletionApi> pumpCompletionHome(
  WidgetTester tester, {
  void Function(Dio)? configure,
}) async {
  final api = CompletionApi();
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = StubAdapter(api.respond);
  configure?.call(dio);
  addTearDown(dio.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository()..restoredUser = testUser,
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

Future<void> tapT7(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openCreateVision(WidgetTester tester) async {
  if (find.text('MAKE A WISH').evaluate().isNotEmpty) {
    await tapT7(tester, find.text('MAKE A WISH'));
    return;
  }
  await tapT7(tester, find.byTooltip('Visions'));
  await tapT7(tester, find.text('CREATE VISION'));
}

Future<void> completeT7(WidgetTester tester) =>
    tapT7(tester, find.byTooltip('Complete Read'));

void delayCompletion(
  Dio dio,
  Completer<ResponseBody> pending,
  List<RequestOptions> requests,
) {
  final original = dio.httpClientAdapter;
  dio.httpClientAdapter = StubAdapter((request) {
    if (!request.path.endsWith('/complete')) {
      return original.fetch(request, null, null);
    }
    requests.add(request);
    return pending.future;
  });
}

Future<void> waitForCompletionRequest(
  WidgetTester tester,
  List<RequestOptions> requests,
) async {
  for (var frame = 0; frame < 20 && requests.isEmpty; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> showHomeTop(WidgetTester tester) async {
  final view = tester.state<ScrollableState>(find.byType(Scrollable).first);
  view.position.jumpTo(view.position.minScrollExtent);
  await tester.pumpAndSettle();
}

Future<void> showToday(WidgetTester tester) async {
  await showHomeTop(tester);
  await tester.scrollUntilVisible(
    find.text('Today'),
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}
