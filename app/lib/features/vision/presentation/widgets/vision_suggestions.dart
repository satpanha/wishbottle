import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';

class VisionSuggestions extends StatelessWidget {
  const VisionSuggestions({super.key, required this.onSelected, this.enabled = true});
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.s8,
    runSpacing: AppSpacing.s8,
    children: [
      for (final title in const ['Learn guitar', 'Run 5K', 'Read more']) _chip(title),
    ],
  );

  Widget _chip(String title) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      boxShadow: AppShadows.chip,
    ),
    child: ActionChip(
      tooltip: 'Use example: $title',
      label: Text(title, style: AppTextStyles.link),
      onPressed: enabled ? () => onSelected(title) : null,
      backgroundColor: AppColors.surface,
      side: AppBorder.side,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
    ),
  );
}
