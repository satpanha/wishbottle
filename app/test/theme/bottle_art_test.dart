import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/widgets/bottle_art.dart';
import 'package:wish_bottle/features/vision/domain/bottle.dart';
import 'package:wish_bottle/widgets/ball_drop_bottle.dart';

import 'theme_harness.dart';

void main() {
  for (final (balls, capacity) in [(0, 0), (0, 4), (2, 4), (4, 4)]) {
    testWidgets(
      'bottle reports $balls of $capacity actual balls',
      (tester) => _actual(tester, balls, capacity),
    );
  }
  testWidgets(
    'decorative bottle does not announce sample progress',
    _decorative,
  );
  testWidgets('falling ball settles into authoritative bottle progress', _drop);
}

Bottle _bottle(int balls, int capacity) => Bottle(
  color: '#1CB0F6',
  balls: balls,
  capacity: capacity,
  isFull: capacity > 0 && balls >= capacity,
);

Future<void> _actual(WidgetTester tester, int balls, int capacity) async {
  final semantics = tester.ensureSemantics();
  try {
    await pumpThemedWidget(tester, BottleArt(bottle: _bottle(balls, capacity)));
    expect(find.bySemanticsLabel('$balls of $capacity balls'), findsOneWidget);
    expect(tester.takeException(), isNull);
  } finally {
    semantics.dispose();
  }
}

Future<void> _decorative(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await pumpThemedWidget(
      tester,
      BottleArt(bottle: _bottle(0, 4), decorative: true, fill: .4),
    );
    expect(find.bySemanticsLabel('0 of 4 balls'), findsNothing);
    expect(tester.takeException(), isNull);
  } finally {
    semantics.dispose();
  }
}

Future<void> _drop(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await _frame(tester, 0);
    expect(find.byKey(const ValueKey('falling-ball')), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 4 balls'), findsOneWidget);
    await _frame(tester, 1);
    expect(find.byKey(const ValueKey('falling-ball')), findsNothing);
    expect(find.bySemanticsLabel('4 of 4 balls'), findsOneWidget);
  } finally {
    semantics.dispose();
  }
}

Future<void> _frame(WidgetTester tester, double progress) => pumpThemedWidget(
  tester,
  BallDropBottle(
    bottle: _bottle(4, 4),
    animation: AlwaysStoppedAnimation(progress),
  ),
);
