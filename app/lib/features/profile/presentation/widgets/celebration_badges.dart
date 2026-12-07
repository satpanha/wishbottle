import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../complete/domain/badge_award.dart';
import '../badge_catalog.dart';

class CelebrationBadges extends StatelessWidget {
  const CelebrationBadges({super.key, required this.badges});
  final List<BadgeAward> badges;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('new-badges'),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('New badges', style: AppTextStyles.sectionTitle),
      for (final badge in badges) _badge(badge),
    ],
  );

  Widget _badge(BadgeAward badge) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s8),
    child: AppCard(
      child: Row(
        children: [
          Icon(badgeDefinition(badge.code, badge.title).icon, color: AppColors.amberDark),
          const SizedBox(width: AppSpacing.s12),
          Expanded(child: Text(badge.title, style: AppTextStyles.field)),
        ],
      ),
    ),
  );
}
