import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';

Future<void> pumpThemedWidget(WidgetTester tester, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
