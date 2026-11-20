import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const WishBottleApp());
}

class WishBottleApp extends StatelessWidget {
  const WishBottleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wish Bottle',
      home: Scaffold(
        appBar: AppBar(title: const Text('Wish Bottle')),
        body: const Center(child: Text('One small step at a time.')),
      ),
    );
  }
}
