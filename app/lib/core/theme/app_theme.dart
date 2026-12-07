import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

ThemeData appTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: WishBottleColors.purple,
      onPrimary: Colors.white,
      secondary: WishBottleColors.blue,
      onSecondary: Color(0xff062e47),
      tertiary: WishBottleColors.yellow,
      surface: Colors.white,
      onSurface: WishBottleColors.ink,
      error: Color(0xffb3261e),
    ),
    scaffoldBackgroundColor: Colors.white,
    dividerColor: WishBottleColors.border,
  );
  return base.copyWith(
    textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: WishBottleColors.ink,
      displayColor: WishBottleColors.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: WishBottleColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.nunito(
        color: WishBottleColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w900,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: WishBottleColors.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: _fieldBorder(),
      enabledBorder: _fieldBorder(),
      focusedBorder: _fieldBorder(WishBottleColors.purple),
      errorBorder: _fieldBorder(const Color(0xffb3261e)),
      focusedErrorBorder: _fieldBorder(const Color(0xffb3261e)),
      labelStyle: GoogleFonts.nunito(
        color: WishBottleColors.muted,
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: WishBottleColors.purple,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: GoogleFonts.nunito(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: .8,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      side: const BorderSide(color: WishBottleColors.border, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: GoogleFonts.nunito(
        color: WishBottleColors.darkPurple,
        fontWeight: FontWeight.w800,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: WishBottleColors.border,
      thickness: 2,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: WishBottleColors.yellow,
      linearTrackColor: WishBottleColors.border,
    ),
  );
}

OutlineInputBorder _fieldBorder([Color color = WishBottleColors.border]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 2),
    );
