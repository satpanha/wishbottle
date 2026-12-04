import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  for (final overdue in [0, 1]) {
    testWidgets(
      'replan banner visibility for overdueTaskCount=$overdue',
      (tester) => _banner(tester, overdue),
    );
  }
  for (final full in [false, true]) {
    testWidgets('share action visibility for isFull=$full', (tester) => _share(tester, full));
  }
  testWidgets('bottle-full celebration offers share achievement', _celebrate);
}

Future<void> _banner(WidgetTester tester, int overdue) async {
  final fake = FakeVisionRepository()
    ..current = Vision.fromJson({...visionJson, 'overdueTaskCount': overdue});
  await pumpT6(tester, fake);
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Re-plan with AI'), overdue > 0 ? findsOneWidget : findsNothing);
  expect(
    find.text("Falling behind is okay. Let's make a fresh plan from today."),
    overdue > 0 ? findsOneWidget : findsNothing,
  );
}

Future<void> _share(WidgetTester tester, bool full) async {
  final fake = FakeVisionRepository()
    ..current = Vision.fromJson({
      ...visionJson,
      'bottle': {'color': '#7772b5', 'balls': full ? 1 : 0, 'capacity': 1, 'isFull': full},
    });
  await pumpT6(tester, fake);
  await tapT7(tester, find.text('Learn').first);
  expect(find.text('Share achievement'), full ? findsOneWidget : findsNothing);
}

Future<void> _celebrate(WidgetTester tester) async {
  await pumpT7(tester);
  await completeT7(tester);
  await tapT7(tester, find.text('Skip'));
  expect(find.text('Your bottle is full!\nYou reached level 2!'), findsOneWidget);
  expect(find.text('Share achievement'), findsNWidgets(2));
}
