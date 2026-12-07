import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';

import '../helpers/fixtures.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets(
    'reopening a Home bottle loads Detail without completing an activity',
    _reopen,
  );
  testWidgets(
    'rapid Home bottle taps open one Detail and Back returns fresh Home',
    _rapidBottle,
  );
  testWidgets(
    'browser Back from Detail refreshes Home bottles and Today',
    _browserBack,
  );
  testWidgets(
    'browser Back during a Today request ignores its late presentation',
    _lateToday,
  );
}

Future<void> _reopen(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  await tapT7(tester, find.byTooltip('Back'));
  api.completed = true;
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Vision detail'), findsOneWidget);
  expect(find.text('Plan review'), findsNothing);
  expect(find.text('Edit plan'), findsOneWidget);
  expect(find.byTooltip('Completed Read'), findsOneWidget);
  expect(
    api.requests.where((request) => request.path.endsWith('/complete')),
    isEmpty,
  );
}

Future<void> _browserBack(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  api.completed = true;
  await _restoreHome(tester);
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  expect(find.text('1 of 1 steps completed · 2026-12-01'), findsOneWidget);
}

Future<void> _rapidBottle(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  final bottle = find.text('Learn').first;
  await tester.tap(bottle);
  await tester.tap(bottle);
  await tester.pumpAndSettle();
  expect(find.text('Vision detail'), findsOneWidget);
  expect(find.text('Plan review'), findsNothing);
  api.completed = true;
  await tapT7(tester, find.byTooltip('Back'));
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
}

Future<void> _lateToday(WidgetTester tester) async {
  final pending = Completer<ResponseBody>();
  final requests = <RequestOptions>[];
  final api = await pumpCompletionHome(
    tester,
    configure: (dio) => delayCompletion(dio, pending, requests),
  );
  await tester.ensureVisible(find.byTooltip('Complete Read'));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Complete Read'));
  await waitForCompletionRequest(tester, requests);
  expect(requests, hasLength(1));
  api.completed = true;
  await _restoreHome(tester);
  pending.complete(jsonResponse(completionJson));
  await tester.pumpAndSettle();
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  expect(find.byType(ReflectionSheet), findsNothing);
  expect(find.text('+130 XP'), findsNothing);
  expect(tester.takeException(), isNull);
}

Future<void> _restoreHome(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      const MethodCall('pushRouteInformation', {'location': '/'}),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}
