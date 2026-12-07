import 'dart:async';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/core/network/auth_interceptor.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';

import '../helpers/fixtures.dart';
import '../helpers/memory_token_storage.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('rapid Today taps send one request and wait for success before animation', _slow);
  testWidgets('401 during Today completion removes Detail and returns to login', _completion401);
  testWidgets(
    '401 saving a Today reflection removes the sheet without celebration',
    _reflection401,
  );
}

Future<void> _slow(WidgetTester tester) async {
  final pending = Completer<ResponseBody>();
  final requests = <RequestOptions>[];
  await pumpCompletionHome(tester, configure: (dio) => delayCompletion(dio, pending, requests));
  await showToday(tester);
  final check = find.byTooltip('Complete Read');
  await tester.ensureVisible(check);
  await tester.pumpAndSettle();
  await tester.tap(check);
  await tester.tap(check);
  await waitForCompletionRequest(tester, requests);
  expect(requests, hasLength(1));
  expect(find.byType(ReflectionSheet), findsNothing);
  expect(find.byKey(const ValueKey('falling-ball')), findsNothing);
  pending.complete(jsonResponse(completionJson));
  await tester.pumpAndSettle();
  expect(find.byType(ReflectionSheet), findsOneWidget);
  expect(find.text('+130 XP'), findsOneWidget);
}

void _authenticate(Dio dio, WidgetTester tester, MemoryTokenStorage storage) {
  final interceptor = AuthInterceptor(storage, () {
    final container = ProviderScope.containerOf(tester.element(find.byType(App)), listen: false);
    container.read(authViewModelProvider).sessionExpired();
  });
  dio.interceptors.add(interceptor);
  addTearDown(interceptor.dispose);
}

Future<void> _completion401(WidgetTester tester) async {
  final storage = MemoryTokenStorage()..token = 'test-token';
  final api = await pumpCompletionHome(
    tester,
    configure: (dio) => _authenticate(dio, tester, storage),
  );
  api.completionFailure = 401;
  await tapT7(tester, find.byTooltip('Complete Read'));
  _expectSignedOut(tester, storage);
}

Future<void> _reflection401(WidgetTester tester) async {
  final storage = MemoryTokenStorage()..token = 'test-token';
  final api = await pumpCompletionHome(
    tester,
    configure: (dio) => _authenticate(dio, tester, storage),
  );
  await tapT7(tester, find.byTooltip('Complete Read'));
  api.reflectionFailure = 401;
  await tester.enterText(find.byType(TextFormField), 'I showed up.');
  await tapT7(tester, find.text('SAVE'));
  _expectSignedOut(tester, storage);
}

void _expectSignedOut(WidgetTester tester, MemoryTokenStorage storage) {
  expect(find.text('Welcome back'), findsOneWidget);
  expect(find.text('Vision detail'), findsNothing);
  expect(find.byType(ReflectionSheet), findsNothing);
  expect(find.text('Keep going'), findsNothing);
  expect(storage.token, isNull);
  expect(tester.takeException(), isNull);
}
