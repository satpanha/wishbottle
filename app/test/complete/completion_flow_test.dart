import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';

import '../helpers/completion_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets(
    'completion animates, updates count, saves reflection, refreshes Home and Today',
    _save,
  );
  testWidgets('Skip sends no reflection and celebrates a full bottle and level', _skip);
  testWidgets('completion failure leaves count unchanged and allows retry', _failure);
  testWidgets('reflection errors stay in the sheet and can be retried', _reflectionFailure);
  testWidgets('disposing during the drop cancels the ticker safely', _dispose);
}

Future<void> _save(WidgetTester tester) async {
  final api = await pumpT7(tester);
  await _drop(tester);
  expect(find.byType(ReflectionSheet), findsOneWidget);
  expect(find.text('1 / 1 balls').hitTestable(), findsNothing);
  expect(find.text('+130 XP'), findsOneWidget);
  expect(find.text(completionJson['encouragement'] as String), findsOneWidget);
  expect(find.text(completionJson['reflectionPrompt'] as String), findsOneWidget);
  await tester.enterText(find.byType(TextFormField), '  I took a small step.  ');
  await tapT7(tester, find.text('SAVE'));
  final request = api.requests.where((request) => request.path.endsWith('/reflection')).single;
  expect(request.method, 'POST');
  expect(request.data, {'text': 'I took a small step.'});
  await tapT7(tester, find.text('Keep going'));
  expect(find.byTooltip('Completed Read'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Back'));
  await _homeProgress(tester);
}

Future<void> _drop(WidgetTester tester) async {
  final check = find.byTooltip('Complete Read');
  await tester.ensureVisible(check);
  await tester.pumpAndSettle();
  await tester.tap(check);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  final falling = find.byKey(const ValueKey('falling-ball'));
  expect(falling, findsOneWidget);
  final start = tester.getTopLeft(falling);
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.getTopLeft(falling).dy, greaterThan(start.dy));
  final progress = tester.widget<Text>(find.byKey(const ValueKey('detail-progress')));
  expect(progress.data, '1 / 1 balls');
  await tester.pumpAndSettle();
  expect(falling, findsNothing);
}

Future<void> _skip(WidgetTester tester) async {
  final api = await pumpT7(tester);
  await completeT7(tester);
  await tapT7(tester, find.text('Skip'));
  expect(find.text('Your bottle is full!\nYou reached level 2!'), findsOneWidget);
  expect(api.requests.where((request) => request.path.endsWith('/reflection')), isEmpty);
  await tapT7(tester, find.text('Keep going'));
  expect(find.byType(ReflectionSheet), findsNothing);
}

Future<void> _failure(WidgetTester tester) async {
  final api = await pumpT7(tester)
    ..completionFailure = 409;
  await completeT7(tester);
  expect(find.text('Please try again.'), findsOneWidget);
  expect(tester.widget<Text>(find.byKey(const ValueKey('detail-progress'))).data, '0 / 1 balls');
  expect(find.byType(ReflectionSheet), findsNothing);
  api.completionFailure = null;
  await completeT7(tester);
  expect(find.byType(ReflectionSheet), findsOneWidget);
}

Future<void> _reflectionFailure(WidgetTester tester) async {
  final api = await pumpT7(tester)
    ..reflectionFailure = 400;
  await completeT7(tester);
  await tapT7(tester, find.text('SAVE'));
  expect(find.text('Write 1–1000 characters, or skip.'), findsOneWidget);
  expect(_posts(api, '/reflection'), 0);
  await tester.enterText(find.byType(TextFormField), 'I showed up.');
  await tapT7(tester, find.text('SAVE'));
  expect(find.text('Please try again.'), findsOneWidget);
  expect(find.byType(ReflectionSheet), findsOneWidget);
  api.reflectionFailure = null;
  await tapT7(tester, find.text('SAVE'));
  expect(_posts(api, '/complete'), 1);
  expect(_posts(api, '/reflection'), 2);
  expect(find.byType(ReflectionSheet), findsNothing);
}

int _posts(CompletionApi api, String suffix) => api.requests
    .where((request) => request.method == 'POST' && request.path.endsWith(suffix))
    .length;

Future<void> _dispose(WidgetTester tester) async {
  await pumpT7(tester);
  await tester.ensureVisible(find.byTooltip('Complete Read'));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Complete Read'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _homeProgress(WidgetTester tester) async {
  await showHomeTop(tester);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  await showToday(tester);
  expect(find.text('1 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(find.text('Read'), findsNothing);
}
