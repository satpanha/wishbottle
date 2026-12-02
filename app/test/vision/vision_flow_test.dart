import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';

import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';

void main() {
  testWidgets(
    'create validates, shows loading, reviews expandable plan, and returns home',
    _create,
  );
  testWidgets('editing and confirmed deletion update the saved plan', _editAndDelete);
  testWidgets('review edits vision, mission, and task fields', _editParentNodes);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _create(WidgetTester tester) async {
  final pending = Completer<Vision>();
  final fake = FakeVisionRepository()..creating = () => pending.future;
  await pumpT6(tester, fake);
  await _tap(tester, find.text('Create vision'));
  await _tap(tester, find.text('Make my plan'));
  expect(find.text('Enter a title.'), findsOneWidget);
  expect(find.text('Use a valid date: YYYY-MM-DD.'), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'Learn');
  await tester.enterText(find.byType(TextFormField).at(2), '2026-12-31');
  await tester.tap(find.text('Make my plan'));
  await tester.pump();
  expect(find.text('Making a kind, practical plan for you…'), findsOneWidget);
  pending.complete(fake.current);
  await tester.pumpAndSettle();
  expect(find.text('Feasibility: 80/100'), findsOneWidget);
  await _expand(tester);
  expect(find.text('Read'), findsOneWidget);
  await _tap(tester, find.text('Looks good'));
  expect(find.text('Your bottles'), findsOneWidget);
}

Future<void> _open(WidgetTester tester, FakeVisionRepository fake) async {
  await pumpT6(tester, fake);
  await _tap(tester, find.text('Learn').first);
  await _expand(tester);
}

Future<void> _expand(WidgetTester tester) async {
  await _tap(tester, find.text('Week 1'));
  await _tap(tester, find.text('Start'));
}

Future<void> _editAndDelete(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _open(tester, fake);
  await _tap(tester, find.byTooltip('Edit Read'));
  await tester.enterText(find.byType(TextFormField).first, 'Practice');
  await tester.enterText(find.byType(TextFormField).last, '31');
  await _tap(tester, find.text('Save'));
  expect(find.text('Choose 5–30 minutes.'), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).last, '15');
  fake.current = _changedVision();
  await _tap(tester, find.text('Save'));
  expect(fake.updated.single.title, 'Practice');
  expect(fake.updated.single.minutes, 15);
  await _deleteActivity(tester, fake);
}

Future<void> _deleteActivity(WidgetTester tester, FakeVisionRepository fake) async {
  await _tap(tester, find.byTooltip('Delete Practice'));
  await _tap(tester, find.text('Keep it'));
  expect(fake.deleted, isEmpty);
  await _tap(tester, find.byTooltip('Delete Practice'));
  fake.current = Vision.fromJson({
    ...visionJson,
    'missions': <Object>[],
    'bottle': {'color': '#7772b5', 'capacity': 0, 'balls': 0, 'isFull': false},
  });
  await _tap(tester, find.text('Delete'));
  expect(fake.deleted.single.id, 'activity-1');
  expect(find.text('0 / 0 balls'), findsOneWidget);
}

Vision _changedVision() => Vision.fromJson({
  ...visionJson,
  'missions': [
    {
      ...missionJson,
      'tasks': [
        {
          ...taskJson,
          'activities': [
            {...activityJson, 'title': 'Practice', 'estimatedMinutes': 15},
          ],
        },
      ],
    },
  ],
});

Future<void> _editParentNodes(WidgetTester tester) async {
  final fake = FakeVisionRepository();
  await _open(tester, fake);
  for (final title in ['Learn', 'Week 1', 'Start']) {
    await _tap(tester, find.byTooltip('Edit $title'));
    await tester.enterText(find.byType(TextFormField).first, 'Updated $title');
    await tester.enterText(find.byType(TextFormField).at(1), 'A kinder description');
    await _tap(tester, find.text('Save'));
    expect(fake.updated.last.title, 'Updated $title');
    expect(fake.updated.last.description, 'A kinder description');
  }
}
