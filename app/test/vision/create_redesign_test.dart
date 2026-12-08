import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets(
    'example fills only editable title without submitting',
    _suggestion,
  );
  testWidgets('examples are disabled while a plan is pending', _pending);
  testWidgets(
    'create stays usable on a small screen with large text and keyboard inset',
    _small,
  );
  testWidgets('plan action is pinned above the footer and keyboard', _footer);
}

Future<void> _open(WidgetTester tester, FakeVisionRepository fake) async {
  await pumpT6(tester, fake);
  await openCreateVision(tester);
  await tester.enterText(find.byType(TextFormField).at(2), '2027-01-01');
}

String _text(WidgetTester tester, int index) => tester
    .widget<TextFormField>(find.byType(TextFormField).at(index))
    .controller!
    .text;

Future<void> _suggestion(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _open(tester, fake);
  await tester.enterText(
    find.byType(TextFormField).at(1),
    'This matters to me',
  );
  await tapT7(tester, find.byTooltip('Use example: Learn guitar'));
  expect(_text(tester, 0), 'Learn guitar');
  expect(_text(tester, 1), 'This matters to me');
  expect(_text(tester, 2), '2027-01-01');
  expect(fake.draft, isNull);
}

Future<void> _pending(WidgetTester tester) async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..creating = () => pending.future;
  await _open(tester, fake);
  await tapT7(tester, find.byTooltip('Use example: Run 5K'));
  await tester.ensureVisible(find.text('MAKE MY PLAN'));
  await tester.tap(find.text('MAKE MY PLAN'));
  await tester.pump();
  final chip = tester.widget<ActionChip>(
    find.widgetWithText(ActionChip, 'Read more'),
  );
  expect(chip.onPressed, isNull);
  pending.complete(fake.current);
  await tester.pumpAndSettle();
}

Future<void> _small(WidgetTester tester) async {
  await _open(tester, FakeVisionRepository());
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = const FakeViewPadding(bottom: 200);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpAndSettle();
  await tapT7(tester, find.byTooltip('Use example: Read more'));
  expect(_text(tester, 0), 'Read more');
  await tester.ensureVisible(find.text('MAKE MY PLAN'));
  expect(tester.takeException(), isNull);
}

Future<void> _footer(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await _open(tester, FakeVisionRepository());
  expect(_planButtonBottom(tester), closeTo(816, 1));
  await _showKeyboard(tester);
  expect(_planButtonBottom(tester), lessThanOrEqualTo(368));
  expect(tester.takeException(), isNull);
}

double _planButtonBottom(WidgetTester tester) => tester
    .getBottomRight(
      find.ancestor(
        of: find.text('MAKE MY PLAN'),
        matching: find.byType(FilledButton),
      ),
    )
    .dy;

Future<void> _showKeyboard(WidgetTester tester) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.viewInsets = const FakeViewPadding(bottom: 200);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpAndSettle();
}
