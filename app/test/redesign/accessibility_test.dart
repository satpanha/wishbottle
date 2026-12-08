import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/theme/app_colors.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';

void main() {
  test('control boundary contrast reaches 3:1 on the field fill', _contrast);
  testWidgets('tab targets are 48px and expose selected state', _navigation);
}

void _contrast() {
  expect(
    _ratio(AppColors.controlBorder, AppColors.fieldFill),
    greaterThanOrEqualTo(3),
  );
  expect(
    _ratio(AppColors.inkMuted, AppColors.fieldFill),
    greaterThanOrEqualTo(4.5),
  );
}

double _ratio(Color first, Color second) {
  final values = [first.computeLuminance(), second.computeLuminance()]..sort();
  return (values[1] + .05) / (values[0] + .05);
}

Future<void> _navigation(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    AppTab? activated;
    await _pumpNavigation(tester, (tab) => activated = tab);
    _expectTabTargets(tester);
    _expectSelectedVisions(tester);
    await _activateHome(tester);
    expect(activated, AppTab.home);
  } finally {
    semantics.dispose();
  }
}

Future<void> _pumpNavigation(
  WidgetTester tester,
  ValueChanged<AppTab> onSelect,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(),
      home: Scaffold(
        bottomNavigationBar: AppBottomNav(
          current: AppTab.visions,
          onSelect: onSelect,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectTabTargets(WidgetTester tester) {
  for (final label in ['Home', 'Visions', 'Profile']) {
    expect(
      tester.getSize(find.byTooltip(label)).height,
      greaterThanOrEqualTo(48),
    );
  }
}

void _expectSelectedVisions(WidgetTester tester) {
  expect(
    tester.getSemantics(find.text('Visions')),
    matchesSemantics(
      label: 'Visions',
      tooltip: 'Visions',
      isButton: true,
      isSelected: true,
      hasSelectedState: true,
      hasTapAction: true,
      isFocusable: true,
      hasFocusAction: true,
    ),
  );
}

Future<void> _activateHome(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
}
