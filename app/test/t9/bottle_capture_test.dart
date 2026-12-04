import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/home/presentation/widgets/bottle_widget.dart';
import 'package:wish_bottle/features/vision/domain/bottle.dart';
import 'package:wish_bottle/features/vision/presentation/widgets/bottle_capture.dart';

void main() {
  testWidgets('RepaintBoundary renders the existing bottle widget to PNG bytes', _capture);
}

Future<void> _capture(WidgetTester tester) async {
  final capture = BottleCapture();
  await tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: RepaintBoundary(
          key: capture.key,
          child: const BottleWidget(
            bottle: Bottle(color: '#7772b5', balls: 1, capacity: 1, isFull: true),
          ),
        ),
      ),
    ),
  );
  final pending = capture.png();
  await tester.pump();
  final bytes = await tester.runAsync(() => pending);
  expect(bytes!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
  expect(bytes.length, greaterThan(100));
}
