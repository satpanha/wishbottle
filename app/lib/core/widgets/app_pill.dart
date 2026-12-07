import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
  });
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s12,
      vertical: AppSpacing.s8,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(color: AppColors.border, width: AppSizes.borderWidth),
    ),
    child: _content,
  );

  Widget get _content => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AppSizes.pillIcon, color: iconColor),
      const SizedBox(width: AppSpacing.s6),
      Flexible(
        child: Text(label, style: AppTextStyles.pill.copyWith(color: color)),
      ),
    ],
  );
}
