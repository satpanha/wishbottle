import 'package:flutter_test/flutter_test.dart';

import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('Back from Detail returns Home and reloads server progress', _back);
  testWidgets('Back after a Detail completion returns directly to refreshed Home', _complete);
  testWidgets('Detail opened from Plan Review also returns to Home', _fromReview);
}

Future<void> _fromReview(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  await tapT7(tester, find.text('Edit plan'));
  await tapT7(tester, find.text('View bottle'));
  expect(find.text('Vision detail'), findsOneWidget);
  expect(find.text('Edit plan'), findsOneWidget);
  api.completed = true;
  await tapT7(tester, find.byTooltip('Back'));
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
}

Future<void> _back(WidgetTester tester) async {
  final api = await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Vision detail'), findsOneWidget);
  final loadsBefore = api.requests.where((request) => request.path == '/today').length;
  api.completed = true;
  await tapT7(tester, find.byTooltip('Back'));
  await showHomeTop(tester);
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  await showToday(tester);
  expect(find.text('1 of 1 steps completed · 2026-12-01'), findsOneWidget);
  expect(
    api.requests.where((request) => request.path == '/today').length,
    greaterThan(loadsBefore),
  );
}

Future<void> _complete(WidgetTester tester) async {
  await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Vision detail'), findsOneWidget);
  await completeT7(tester);
  await tapT7(tester, find.text('Skip'));
  await tapT7(tester, find.text('Keep going'));
  await tapT7(tester, find.byTooltip('Back'));
  expect(find.text('Your bottles'), findsOneWidget);
  expect(find.text('1 / 1 balls'), findsOneWidget);
  await showToday(tester);
  expect(find.text('1 of 1 steps completed · 2026-12-01'), findsOneWidget);
}
