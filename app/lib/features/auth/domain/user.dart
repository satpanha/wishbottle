import '../../../core/utils/json.dart';
import 'badge.dart';

class User {
  User({
    required this.id,
    required this.email,
    required this.name,
    required this.timezone,
    required this.xp,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActiveDate,
    required List<Badge> badges,
  }) : badges = List.unmodifiable(badges);

  final String id, email, name, timezone;
  final int xp, level, xpIntoLevel, xpForNextLevel, currentStreak, longestStreak;
  final String? lastActiveDate;
  final List<Badge> badges;

  factory User.fromJson(Json json) => User(
    id: json['id'] as String,
    email: json['email'] as String,
    name: json['name'] as String,
    timezone: json['timezone'] as String,
    xp: json['xp'] as int,
    level: json['level'] as int,
    xpIntoLevel: json['xpIntoLevel'] as int,
    xpForNextLevel: json['xpForNextLevel'] as int,
    currentStreak: json['currentStreak'] as int,
    longestStreak: json['longestStreak'] as int,
    lastActiveDate: json['lastActiveDate'] as String?,
    badges: parseList(json['badges'], Badge.fromJson),
  );
}
