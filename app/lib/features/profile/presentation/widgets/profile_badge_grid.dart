import 'package:material_ui/material_ui.dart';

import '../badge_catalog.dart';

class ProfileBadgeGrid extends StatelessWidget {
  const ProfileBadgeGrid({super.key, required this.badges});
  final List<ProfileBadge> badges;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 12, runSpacing: 12, children: [for (final badge in badges) _tile(badge)]);

  Widget _tile(ProfileBadge badge) => SizedBox(
    width: 150,
    child: Card(
      key: ValueKey('badge-${badge.code}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(badge.icon),
            Text(badge.title, textAlign: TextAlign.center),
            if (badge.earnedAt == null) const Icon(Icons.lock_outline),
            Text(badge.status, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
