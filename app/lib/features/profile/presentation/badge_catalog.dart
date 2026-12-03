import 'package:material_ui/material_ui.dart' hide Badge;

import '../../auth/domain/badge.dart';
import '../../auth/domain/user.dart';

typedef BadgeDefinition = ({String title, IconData icon});
const badgeCatalog = <String, BadgeDefinition>{
  'first_ball': (title: 'First Ball', icon: Icons.sports_baseball_outlined),
  'streak_3': (title: '3-Day Streak', icon: Icons.local_fire_department_outlined),
  'streak_7': (title: '7-Day Streak', icon: Icons.whatshot_outlined),
  'bottle_full': (title: 'Bottle Full', icon: Icons.celebration_outlined),
  'level_5': (title: 'Level 5', icon: Icons.star_outline),
  'reflector': (title: 'Reflector', icon: Icons.self_improvement),
};

BadgeDefinition badgeDefinition(String code, String serverTitle) =>
    badgeCatalog[code] ?? (title: serverTitle, icon: Icons.emoji_events_outlined);

class ProfileBadge {
  const ProfileBadge(this.code, this.title, this.icon, this.earnedAt);
  final String code, title;
  final IconData icon;
  final String? earnedAt;
  String get status => earnedAt == null ? 'Locked' : 'Earned ${earnedAt!.split('T').first}';
}

List<ProfileBadge> profileBadges(User user) {
  final earned = {for (final badge in user.badges) badge.code: badge};
  return List.unmodifiable([
    for (final entry in badgeCatalog.entries) _badge(entry.key, entry.value, earned[entry.key]),
    for (final badge in earned.values)
      if (!badgeCatalog.containsKey(badge.code))
        _badge(badge.code, badgeDefinition(badge.code, badge.title), badge),
  ]);
}

ProfileBadge _badge(String code, BadgeDefinition definition, Badge? earned) =>
    ProfileBadge(code, definition.title, definition.icon, earned?.earnedAt);
