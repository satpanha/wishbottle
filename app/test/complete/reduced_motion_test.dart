import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/features/complete/presentation/widgets/reflection_sheet.dart';

import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets(
    'reduced motion skips the drop while preserving completion and reflection',
    _complete,
  );
  testWidgets('tab animation duration is zero only when motion is disabled', _tabs);
}

Future<void> _complete(WidgetTester tester) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await pumpT7(tester);
  final complete = find.byTooltip('Complete Read');
  await tester.scrollUntilVisible(complete, 150, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(complete);
  await tester.pumpAndSettle();
  await tester.tap(complete);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(find.byKey(const ValueKey('falling-ball')), findsNothing);
  await tester.pumpAndSettle();
  expect(find.text('+130 XP'), findsOneWidget);
  expect(find.byType(ReflectionSheet), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _tabs(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          bottomNavigationBar: AppBottomNav(current: AppTab.home, onSelect: (_) {}),
        ),
      ),
    ),
  );
  expect(
    tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)).first.duration,
    Duration.zero,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: AppBottomNav(current: AppTab.home, onSelect: (_) {}),
      ),
    ),
  );
  expect(
    tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)).first.duration,
    const Duration(milliseconds: 200),
  );
}
