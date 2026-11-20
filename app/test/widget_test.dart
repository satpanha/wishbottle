import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/main.dart';

void main() {
  testWidgets('shows the Wish Bottle shell', (tester) async {
    await tester.pumpWidget(const WishBottleApp());

    expect(find.text('Wish Bottle'), findsOneWidget);
    expect(find.text('One small step at a time.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
