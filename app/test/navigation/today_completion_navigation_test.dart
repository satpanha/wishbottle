import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';

import '../helpers/completion_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('Today check reuses the completion flow, Skip, and combined celebration', _skip);
  testWidgets('Today reflection Save returns to refreshed Home', _save);
  testWidgets('Today completion failure shows no success effects', _failure);
}

Future<CompletionApi> _complete(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  await showToday(tester);
  expect(find.byTooltip('Complete Read'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Complete Read'));
  expect(find.byType(ReflectionSheet), findsOneWidget);
  expect(find.text(completionJson['encouragement'] as String), findsOneWidget);
  expect(find.text(completionJson['reflectionPrompt'] as String), findsOneWidget);
  expect(find.text('+130 XP'), findsOneWidget);
  expect(_requests(api, '/complete'), hasLength(1));
  return api;
}

Future<void> _skip(WidgetTester tester) async {
  final api = await _complete(tester);
  await tapT7(tester, find.text('Skip'));
  expect(find.text('Your bottle is full!\nYou reached level 2!'), findsOneWidget);
  await tapT7(tester, find.text('Keep going'));
  await _expectHome(tester);
  expect(_requests(api, '/reflection'), isEmpty);
}

Future<void> _save(WidgetTester tester) async {
  final api = await _complete(tester);
  await tester.enterText(find.byType(TextFormField), '  I made a start.  ');
  await tapT7(tester, find.text('SAVE'));
  expect(_requests(api, '/reflection').single.data, {'text': 'I made a start.'});
  await tapT7(tester, find.text('Keep going'));
  await _expectHome(tester);
}

Future<void> _failure(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester)
    ..completionFailure = 409;
  await showToday(tester);
  expect(find.byTooltip('Complete Read'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Complete Read'));
  expect(find.text('Please try again.'), findsOneWidget);
  expect(find.byType(ReflectionSheet), findsNothing);
  expect(find.text('+130 XP'), findsNothing);
  expect(_requests(api, '/complete'), hasLength(1));
  await tapT7(tester, find.byTooltip('Back'));
  await showHomeTop(tester);
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('0 / 1 balls'), findsOneWidget);
}

Iterable<RequestOptions> _requests(CompletionApi api, String suffix) =>
    api.requests.where((request) => request.method == 'POST' && request.path.endsWith(suffix));

Future<void> _expectHome(WidgetTester tester) async {
  await showHomeTop(tester);
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  await showToday(tester);
  expect(find.text('1 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(find.byTooltip('Complete Read'), findsNothing);
}
