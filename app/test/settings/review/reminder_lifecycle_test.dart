import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/settings/presentation/reminder_lifecycle_observer.dart';

void main() {
  testWidgets('resume reconciles reminders and disposal removes the listener', _resume);
}

Future<void> _resume(WidgetTester tester) async {
  var resumed = 0;
  final observer = ReminderLifecycleObserver(() => resumed++);
  observer.start();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  expect(resumed, 1);
  observer.dispose();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  expect(resumed, 1);
}
