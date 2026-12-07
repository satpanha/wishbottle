import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Hard, offset shadows from the mock. All have zero blur.
abstract final class AppShadows {
  static const primaryButton = [
    BoxShadow(color: AppColors.primaryDark, offset: Offset(0, 4)),
  ];
  static const secondaryButton = [
    BoxShadow(color: AppColors.border, offset: Offset(0, 4)),
  ];
  static const hero = [
    BoxShadow(color: AppColors.primaryDark, offset: Offset(0, 5)),
  ];
  static const activeNode = [
    BoxShadow(color: AppColors.primaryDark, offset: Offset(0, 6)),
  ];
  static const inactiveNode = [
    BoxShadow(color: AppColors.shadowMuted, offset: Offset(0, 6)),
  ];
  static const badge = [
    BoxShadow(color: AppColors.shadowMuted, offset: Offset(0, 4)),
  ];
  static const avatar = [
    BoxShadow(color: AppColors.skyDark, offset: Offset(0, 4)),
  ];
  static const chip = [
    BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
  ];
}
