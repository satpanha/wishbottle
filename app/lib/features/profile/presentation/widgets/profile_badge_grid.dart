import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../badge_catalog.dart';

class ProfileBadgeGrid extends StatelessWidget {
  const ProfileBadgeGrid({super.key, required this.badges});
  final List<ProfileBadge> badges;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 8,
    mainAxisSpacing: 14,
    childAspectRatio: .82,
    children: [for (final badge in badges) _tile(badge)],
  );

  Widget _tile(ProfileBadge badge) => Column(
    key: ValueKey('badge-${badge.code}'),
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: badge.earnedAt == null ? WishBottleColors.border : WishBottleColors.lavender,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(color: Color(0x22000000), offset: Offset(0, 3), blurRadius: 0),
          ],
        ),
        child: Icon(
          badge.icon,
          color: badge.earnedAt == null
              ? WishBottleColors.muted
              : WishBottleColors.darkPurple,
          size: 28,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        badge.title,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
      Text(
        badge.status,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 10, color: WishBottleColors.muted),
      ),
    ],
  );
}
