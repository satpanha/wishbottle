import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../badge_catalog.dart';

class ProfileBadgeGrid extends StatelessWidget {
  const ProfileBadgeGrid({super.key, required this.badges});
  final List<ProfileBadge> badges;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14);
      final columns = scale > 20 ? 1 : 2;
      final tileWidth = (constraints.maxWidth - AppSpacing.s12 * (columns - 1)) / columns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Milestones', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s12,
            children: [for (final badge in badges) _tile(badge, tileWidth)],
          ),
        ],
      );
    },
  );

  Widget _tile(ProfileBadge badge, double width) => SizedBox(
    width: width,
    child: AppCard(
      key: ValueKey('badge-${badge.code}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            badge.icon,
            color: badge.earnedAt == null ? AppColors.inkMuted : AppColors.amberDark,
          ),
          Text(badge.title, style: AppTextStyles.field),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              if (badge.earnedAt == null) ...[
                const Icon(Icons.lock_outline, color: AppColors.inkMuted),
                const SizedBox(width: AppSpacing.s4),
              ],
              Expanded(child: Text(badge.status, style: AppTextStyles.meta)),
            ],
          ),
        ],
      ),
    ),
  );
}
