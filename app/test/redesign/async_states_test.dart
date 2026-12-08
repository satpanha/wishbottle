import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/async_value_view.dart';
import 'package:wish_bottle/core/widgets/app_status_view.dart';

void main() {
  testWidgets('async loading names the operation in live semantics', _loading);
  testWidgets('async failure hides source details and offers one retry', _error);
  testWidgets('empty status presents its next action', _empty);
}

Future<void> _loading(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await _pump(tester, const AsyncLoading<String>());
    final status = tester.getSemantics(find.byKey(const ValueKey('app-status-live-region')));
    expect(status.label, 'Loading your account');
    expect(status.flagsCollection.isLiveRegion, isTrue);
    expect(find.text('Loading your account'), findsOneWidget);
  } finally {
    semantics.dispose();
  }
}

Future<void> _error(WidgetTester tester) async {
  var retries = 0;
  await _pump(
    tester,
    AsyncError<String>(StateError('private backend trace'), StackTrace.current),
    retry: () => retries++,
  );
  expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  expect(find.textContaining('private backend trace'), findsNothing);
  await tester.tap(find.text('Try again'));
  expect(retries, 1);
}

Future<void> _empty(WidgetTester tester) async {
  var actions = 0;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppStatusView.empty(
          message: 'No visions yet.',
          actionLabel: 'Create a vision',
          onAction: () => actions++,
        ),
      ),
    ),
  );
  expect(find.text('No visions yet.'), findsOneWidget);
  await tester.tap(find.text('Create a vision'));
  expect(actions, 1);
}

Future<void> _pump(
  WidgetTester tester,
  AsyncValue<String> value, {
  VoidCallback? retry,
  String loadingMessage = 'Loading your account',
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: AsyncValueView<String>(
        value: value,
        builder: Text.new,
        onRetry: retry,
        loadingMessage: loadingMessage,
      ),
    ),
  ),
);
