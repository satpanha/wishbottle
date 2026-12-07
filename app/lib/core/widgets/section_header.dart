import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: AppTextStyles.sectionTitle),
      if (subtitle != null) ...[
        const SizedBox(height: AppSpacing.s4),
        Text(subtitle!, style: AppTextStyles.bodyMuted),
      ],
    ],
  );
}
