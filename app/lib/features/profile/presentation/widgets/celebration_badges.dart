import 'package:material_ui/material_ui.dart';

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
      Text('New badges', style: Theme.of(context).textTheme.titleMedium),
      for (final badge in badges)
        ListTile(
          leading: Icon(badgeDefinition(badge.code, badge.title).icon),
          title: Text(badge.title),
        ),
    ],
  );
}
