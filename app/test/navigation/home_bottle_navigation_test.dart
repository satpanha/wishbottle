import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets('Home bottle opens Detail, whose Edit plan action opens Review', _bottle);
  testWidgets('creating a vision still opens Plan Review directly', _create);
}

Future<void> _bottle(WidgetTester tester) async {
  await pumpCompletionHome(tester);
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Vision detail'), findsOneWidget);
  expect(find.text('Plan review'), findsNothing);
  expect(find.text('Edit plan'), findsOneWidget);
  await tapT7(tester, find.text('Edit plan'));
  expect(find.text('Plan review'), findsOneWidget);
  expect(find.text('Feasibility: 80/100'), findsOneWidget);
  await tapT7(tester, find.text('Week 1'));
  await tapT7(tester, find.text('Start'));
  expect(find.byTooltip('Edit Read'), findsOneWidget);
}

Future<void> _create(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  await tapT7(tester, find.text('Create vision'));
  await tester.enterText(find.byType(TextFormField).at(0), 'Learn');
  await tester.enterText(find.byType(TextFormField).at(2), '2026-12-31');
  await tapT7(tester, find.text('MAKE MY PLAN'));
  expect(find.text('Plan review'), findsOneWidget);
  expect(find.text('Vision detail'), findsNothing);
  await tapT7(tester, find.text('View bottle'));
  expect(find.text('Edit plan'), findsOneWidget);
  await tapT7(tester, find.byTooltip('Back'));
  expect(find.text('Your bottles'), findsOneWidget);
}
