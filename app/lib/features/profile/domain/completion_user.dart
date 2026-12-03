import '../../auth/domain/user.dart';
import '../../complete/domain/complete_result.dart';

User completionUser(User user, CompleteResult result) => User(
  id: user.id,
  email: user.email,
  name: user.name,
  timezone: user.timezone,
  xp: result.user.xp,
  level: result.user.level,
  xpIntoLevel: result.user.xp % user.xpForNextLevel,
  xpForNextLevel: user.xpForNextLevel,
  currentStreak: result.user.currentStreak,
  longestStreak: result.user.longestStreak,
  lastActiveDate: user.lastActiveDate,
  badges: user.badges,
);
