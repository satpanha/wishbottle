import 'package:material_ui/material_ui.dart';

/// Colours taken from `docs/design/mock.html`.
abstract final class AppColors {
  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFFAF9F5);
  static const transparent = Color(0x00000000);
  static const ink = Color(0xFF3C3C3C);
  static const inkMuted = Color(0xFF6B6B6B);
  static const inkDisabled = Color(0xFF8A8A8A);
  static const border = Color(0xFFE5E5E5);
  static const controlBorder = Color(0xFF777777);
  static const shadowMuted = Color(0xFFCFCFCF);
  static const fieldFill = Color(0xFFF7F7F7);
  static const primary = Color(0xFF6B4EE6);
  static const primaryDark = Color(0xFF4B32B8);
  static const primaryTint = Color(0xFFEDE9FF);
  static const sky = Color(0xFF1CB0F6);
  static const skyDark = Color(0xFF0B6EA8);
  static const skyInk = Color(0xFF062E47);
  static const amber = Color(0xFFFF9600);
  static const amberDark = Color(0xFFB35400);
  static const gold = Color(0xFFFFC800);
  static const error = Color(0xFFB3261E);

  static Color fromHex(String value, {Color fallback = primary}) {
    final normalized = value.replaceFirst('#', '');
    final parsed = int.tryParse(normalized, radix: 16);
    if (parsed == null) return fallback;
    return Color(normalized.length <= 6 ? parsed | 0xFF000000 : parsed);
  }
}
