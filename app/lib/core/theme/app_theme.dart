import 'package:material_ui/material_ui.dart';

ThemeData appTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff7772b5)),
  scaffoldBackgroundColor: const Color(0xfff5f7fc),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);
