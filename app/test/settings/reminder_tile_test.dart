import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/settings/presentation/widgets/reminder_tile.dart';
import 'package:wish_bottle/core/widgets/app_card.dart';
import '../helpers/fake_reminder_dependencies.dart';

void main() {
  testWidgets('default reminder is off; time tile opens picker at 20:00', _picker);
  testWidgets('permission denied keeps Profile switch off and shows a clear message', _denied);
  testWidgets('unsupported platform disables the tile without plugin calls', _unsupported);
  testWidgets('saved reminder switch and time share one card', _grouped);
}

Future<void> _grouped(WidgetTester tester) async {
  await _pump(tester, FakeReminderScheduler());
  expect(
    find.ancestor(of: find.byType(SwitchListTile), matching: find.byType(AppCard)),
    findsOneWidget,
  );
  expect(find.text('8:00 PM'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _pump(WidgetTester tester, FakeReminderScheduler scheduler) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reminderSchedulerProvider.overrideWithValue(scheduler),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
      child: const MaterialApp(home: Scaffold(body: ReminderTile())),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _picker(WidgetTester tester) async {
  final scheduler = FakeReminderScheduler();
  await _pump(tester, scheduler);
  expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isFalse);
  expect(scheduler.permissionRequests, 0);
  await tester.tap(find.text('Reminder time'));
  await tester.pumpAndSettle();
  expect(
    tester.widget<TimePickerDialog>(find.byType(TimePickerDialog)).initialTime,
    const TimeOfDay(hour: 20, minute: 0),
  );
}

Future<void> _denied(WidgetTester tester) async {
  await _pump(tester, FakeReminderScheduler()..permission = false);
  await tester.tap(find.byType(SwitchListTile));
  await tester.pumpAndSettle();
  expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isFalse);
  expect(find.textContaining('permission was denied'), findsOneWidget);
}

Future<void> _unsupported(WidgetTester tester) async {
  final scheduler = FakeReminderScheduler()..available = false;
  await _pump(tester, scheduler);
  expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged, isNull);
  expect(find.text('Reminders are available on Android and iOS.'), findsOneWidget);
  expect(find.text('Reminder time'), findsNothing);
  expect(scheduler.permissionRequests, 0);
}
