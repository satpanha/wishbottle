import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/network/api_exception.dart';
import 'package:wish_bottle/core/utils/constants.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';

void main() {
  testWidgets('5xx retains the edit draft and Retry resends the same values', _retry);
  testWidgets('saving keeps the dialog open with its entered text', _pending);
  testWidgets('Cancel dismisses a failed edit without retrying', _cancel);
}

Future<void> _open(WidgetTester tester, FakeVisionRepository fake) async {
  await pumpT6(tester, fake);
  await tester.tap(find.text('Learn').first);
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Edit Learn'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, 'My draft');
}

Future<void> _retry(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _open(tester, fake);
  fake.failure = const ApiException('SQL private detail', statusCode: 503);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.text('My draft'), findsOneWidget);
  expect(
    find.descendant(of: find.byType(AlertDialog), matching: find.text(genericApiErrorMessage)),
    findsOneWidget,
  );
  expect(find.textContaining('SQL'), findsNothing);
  fake.failure = null;
  await tester.tap(find.text('Retry'));
  await tester.pumpAndSettle();
  expect(fake.updated, hasLength(2));
  expect(fake.updated.last.title, fake.updated.first.title);
  expect(fake.updated.last.description, fake.updated.first.description);
  expect(fake.updated.last.date, fake.updated.first.date);
  expect(find.byType(AlertDialog), findsNothing);
}

Future<void> _pending(WidgetTester tester) async {
  final pending = Completer<void>();
  final fake = FakeVisionRepository()..saving = () => pending.future;
  await _open(tester, fake);
  await tester.tap(find.text('Save'));
  await tester.pump();
  expect(find.byType(AlertDialog), findsOneWidget);
  expect(find.text('My draft'), findsOneWidget);
  expect(tester.widget<TextFormField>(find.byType(TextFormField).first).enabled, isFalse);
  pending.complete();
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsNothing);
}

Future<void> _cancel(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _open(tester, fake);
  fake.failure = StateError('private');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Cancel'));
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsNothing);
  expect(fake.updated, hasLength(1));
}
