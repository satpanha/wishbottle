import '../../../core/utils/json.dart';

class CompletionProgress {
  const CompletionProgress({
    required this.xp,
    required this.level,
    required this.leveledUp,
    required this.currentStreak,
    required this.longestStreak,
  });
  final int xp, level, currentStreak, longestStreak;
  final bool leveledUp;

  factory CompletionProgress.fromJson(Json json) => CompletionProgress(
    xp: json['xp'] as int,
    level: json['level'] as int,
    leveledUp: json['leveledUp'] as bool,
    currentStreak: json['currentStreak'] as int,
    longestStreak: json['longestStreak'] as int,
  );
}
