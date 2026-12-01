import '../../../core/utils/json.dart';

class ShareResult {
  const ShareResult({
    required this.text,
    required this.balls,
    required this.capacity,
    required this.level,
    required this.currentStreak,
  });
  final String text;
  final int balls, capacity, level, currentStreak;

  factory ShareResult.fromJson(Json json) => ShareResult(
    text: json['text'] as String,
    balls: json['balls'] as int,
    capacity: json['capacity'] as int,
    level: json['level'] as int,
    currentStreak: json['currentStreak'] as int,
  );
}
