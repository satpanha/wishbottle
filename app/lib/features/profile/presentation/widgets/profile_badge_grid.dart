import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../badge_catalog.dart';

class ProfileBadgeGrid extends StatelessWidget {
  const ProfileBadgeGrid({super.key, required this.badges});
  final List<ProfileBadge> badges;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _grid(context, constraints.maxWidth),
  );

  Widget _grid(BuildContext context, double width) {
    final columns = _columns(context);
    final tileWidth = (width - AppSpacing.s8 * (columns - 1)) / columns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Badges', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s16,
          children: [for (final badge in badges) _tile(badge, tileWidth)],
        ),
      ],
    );
  }

  int _columns(BuildContext context) {
    if (!usesLargeText(context)) return AppLayout.badgeColumns;
    return MediaQuery.sizeOf(context).width < AppLayout.compactWidth
        ? 1
        : AppLayout.largeBadgeColumns;
  }

  Widget _tile(ProfileBadge badge, double width) => Semantics(
    key: ValueKey('badge-${badge.code}'),
    container: true,
    label: '${badge.title}, ${badge.status}',
    excludeSemantics: true,
    child: _tileContent(badge, width),
  );

  Widget _tileContent(ProfileBadge badge, double width) => SizedBox(
    width: width,
    child: Column(
      children: [
        _medallion(badge),
        const SizedBox(height: AppSpacing.s6),
        Text(
          badge.title,
          style: AppTextStyles.meta,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          badge.status,
          style: AppTextStyles.smallMeta,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  Widget _medallion(ProfileBadge badge) => Container(
    key: ValueKey('badge-circle-${badge.code}'),
    width: AppSizes.badge,
    height: AppSizes.badge,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: badge.earnedAt == null ? AppColors.border : AppColors.gold,
      boxShadow: AppShadows.badge,
    ),
    child: Icon(
      badge.earnedAt == null ? Icons.lock_outline : badge.icon,
      size: AppSizes.badgeIcon,
      color: badge.earnedAt == null ? AppColors.inkMuted : AppColors.ink,
    ),
  );
}
