import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Spacing steps used by the mock layout.
abstract final class AppSpacing {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s18 = 18.0;
  static const s20 = 20.0;
  static const s22 = 22.0;
  static const s24 = 24.0;
  static const s28 = 28.0;
  static const s36 = 36.0;
  static const s48 = 48.0;
}

abstract final class AppRadii {
  static const progress = 8.0;
  static const pill = 14.0;
  static const card = 16.0;
  static const hero = 20.0;
}

abstract final class AppSizes {
  static const buttonHeight = 52.0;
  static const tapTarget = 44.0;
  static const navItemHeight = 52.0;
  static const avatar = 72.0;
  static const mascotWidth = 92.0;
  static const mascotHeight = 124.0;
  static const bottleCardWidth = 180.0;
  static const bottleCardTextHeight = 96.0;
  static const badge = 64.0;
  static const pathNode = 72.0;
  static const xpBarHeight = 16.0;
  static const toggleWidth = 48.0;
  static const toggleHeight = 28.0;
  static const borderWidth = 2.0;
  static const pillIcon = 22.0;
  static const navIcon = 24.0;
  static const statIcon = 28.0;
  static const badgeIcon = 26.0;
  static const spinner = 22.0;
}

abstract final class AppMotion {
  static const standard = Duration(milliseconds: 200);
  static const none = Duration.zero;
}

abstract final class AppLayout {
  static const compactWidth = 360.0;
  static const textReferenceSize = 14.0;
  static const largeTextSize = 20.0;
  static const badgeColumns = 3;
  static const largeBadgeColumns = 2;
}

abstract final class AppBorder {
  static const side = BorderSide(
    color: AppColors.border,
    width: AppSizes.borderWidth,
  );
  static const focusedSide = BorderSide(
    color: AppColors.primary,
    width: AppSizes.borderWidth,
  );
}
