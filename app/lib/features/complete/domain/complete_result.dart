import '../../../core/utils/json.dart';
import '../../vision/domain/activity.dart';
import 'badge_award.dart';
import 'completion_bottle.dart';
import 'completion_progress.dart';

class CompleteResult {
  CompleteResult({
    required this.activity,
    required this.xpGained,
    required this.user,
    required this.bottle,
    required this.taskCompleted,
    required List<BadgeAward> newBadges,
    required this.encouragement,
    required this.reflectionPrompt,
  }) : newBadges = List.unmodifiable(newBadges);
  final Activity activity;
  final int xpGained;
  final CompletionProgress user;
  final CompletionBottle bottle;
  final bool taskCompleted;
  final List<BadgeAward> newBadges;
  final String encouragement, reflectionPrompt;

  factory CompleteResult.fromJson(Json json) => CompleteResult(
    activity: Activity.fromJson(json['activity'] as Json),
    xpGained: json['xpGained'] as int,
    user: CompletionProgress.fromJson(json['user'] as Json),
    bottle: CompletionBottle.fromJson(json['bottle'] as Json),
    taskCompleted: json['taskCompleted'] as bool,
    newBadges: parseList(json['newBadges'], BadgeAward.fromJson),
    encouragement: json['encouragement'] as String,
    reflectionPrompt: json['reflectionPrompt'] as String,
  );
}
