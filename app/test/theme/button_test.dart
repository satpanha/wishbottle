import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/core/widgets/primary_button.dart';

void main() {
  testWidgets(
    'busy button keeps its accessible action name and cannot submit',
    _busy,
  );
  testWidgets('primary and secondary actions respond once to a tap', _actions);
  testWidgets('button expands for large text on a narrow screen', _largeText);
}

Future<void> _pump(WidgetTester tester, Widget child, {double scale = 1}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _buttonFrame(child),
        ),
      ),
    );

Widget _buttonFrame(Widget child) => Scaffold(
  body: Center(child: SizedBox(width: 240, child: child)),
);

Future<void> _busy(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    var taps = 0;
    await _pump(
      tester,
      PrimaryButton(label: 'Save', isLoading: true, onPressed: () => taps++),
    );
    expect(find.bySemanticsLabel('Save'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
  } finally {
    semantics.dispose();
  }
}

Future<void> _actions(WidgetTester tester) async {
  var primary = 0, secondary = 0;
  await _pump(
    tester,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrimaryButton(label: 'Save', onPressed: () => primary++),
        PrimaryButton.secondary(label: 'Cancel', onPressed: () => secondary++),
      ],
    ),
  );
  await tester.tap(find.text('SAVE'));
  await tester.tap(find.text('CANCEL'));
  expect(primary, 1);
  expect(secondary, 1);
}

Future<void> _largeText(WidgetTester tester) async {
  await _pump(
    tester,
    PrimaryButton(label: 'Make my plan', onPressed: () {}),
    scale: 2,
  );
  expect(
    tester.getSize(find.byType(FilledButton)).height,
    greaterThanOrEqualTo(52),
  );
  expect(find.text('MAKE MY PLAN'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
