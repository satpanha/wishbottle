import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Text styles from the mock. Sizes and weights are intentionally explicit.
abstract final class AppTextStyles {
  static const fontFamily = 'Nunito';

  static const authTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const greeting = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const profileName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const statValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const field = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const bodyMuted = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.inkMuted,
  );
  static const meta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: AppColors.inkMuted,
  );
  static const smallMeta = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.inkMuted,
  );
  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: .6,
    color: AppColors.inkMuted,
  );
  static const navLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    color: AppColors.inkMuted,
  );
  static const button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w900,
    letterSpacing: .8,
    color: AppColors.surface,
  );
  static const pill = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );
  static const avatar = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: AppColors.skyInk,
  );
  static const link = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.primaryDark,
  );
}
