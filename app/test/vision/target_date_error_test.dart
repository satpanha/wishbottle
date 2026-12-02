import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/network/api_exception.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';

const message = 'Target date must be today or later.';
const pastDate = '2000-01-01';

void main() {
  testWidgets('create submits past dates and shows server 400 beside the date', _create);
  testWidgets('edit submits past dates and retains server 400 beside the date', _edit);
}

Future<void> _create(WidgetTester tester) async {
  final fake = FakeVisionRepository()..failure = const ApiException(message, statusCode: 400);
  await pumpT6(tester, fake);
  await tester.tap(find.text('Create vision'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, 'Learn');
  await tester.enterText(find.byType(TextFormField).last, pastDate);
  await tester.tap(find.text('Make my plan'));
  await tester.pumpAndSettle();
  expect(fake.draft!.targetDate, pastDate);
  _expectDateError(tester);
}

Future<void> _edit(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await pumpT6(tester, fake);
  await tester.tap(find.text('Learn').first);
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Edit Learn'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, pastDate);
  fake.failure = const ApiException(message, statusCode: 400);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  expect(fake.updated.single.date, pastDate);
  expect(find.byType(AlertDialog), findsOneWidget);
  _expectDateError(tester);
}

void _expectDateError(WidgetTester tester) {
  final date = tester.widget<TextFormField>(find.byType(TextFormField).last);
  expect(date.controller!.text, pastDate);
  final field = find.ancestor(of: find.text(pastDate), matching: find.byType(TextField));
  expect(tester.widget<TextField>(field).decoration!.errorText, message);
}
