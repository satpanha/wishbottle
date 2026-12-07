import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixtures.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('reflection announces encouragement and retains failed draft with keyboard', _sheet);
  testWidgets('celebration and actual awarded badges remain readable at 2x', _celebration);
}

void _phone(WidgetTester tester, {bool keyboard = false}) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  if (keyboard) tester.view.viewInsets = const FakeViewPadding(bottom: 200);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _sheet(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    final api = await pumpT7(tester)
      ..reflectionFailure = 400;
    await completeT7(tester);
    _phone(tester, keyboard: true);
    await tester.pumpAndSettle();
    final heading = tester.getSemantics(find.text(completionJson['encouragement'] as String));
    expect(heading.flagsCollection.isLiveRegion, isTrue);
    await tester.enterText(find.byType(TextFormField), 'I showed up today.');
    await tapT7(tester, find.text('SAVE'));
    expect(find.text('Please try again.'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'I showed up today.',
    );
    expect(api.requests.where((request) => request.path.endsWith('/complete')), hasLength(1));
    await tapT7(tester, find.text('Skip'));
    expect(tester.takeException(), isNull);
  } finally {
    semantics.dispose();
  }
}

Future<void> _celebration(WidgetTester tester) async {
  await pumpT7(tester);
  await completeT7(tester);
  await tapT7(tester, find.text('Skip'));
  _phone(tester);
  await tester.pumpAndSettle();
  expect(find.text('Your bottle is full!\nYou reached level 2!'), findsOneWidget);
  expect(find.text('First Ball'), findsOneWidget);
  await tapT7(tester, find.text('Keep going'));
  expect(find.byType(AlertDialog), findsNothing);
  expect(tester.takeException(), isNull);
}
