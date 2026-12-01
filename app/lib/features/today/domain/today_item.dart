import '../../../core/utils/json.dart';
import '../../vision/domain/activity.dart';

class TodayTask {
  const TodayTask({required this.id, required this.title});
  final String id, title;
  factory TodayTask.fromJson(Json json) =>
      TodayTask(id: json['id'] as String, title: json['title'] as String);
}

class TodayVision {
  const TodayVision({required this.id, required this.title, required this.bottleColor});
  final String id, title, bottleColor;
  factory TodayVision.fromJson(Json json) => TodayVision(
    id: json['id'] as String,
    title: json['title'] as String,
    bottleColor: json['bottleColor'] as String,
  );
}

class TodayItem {
  const TodayItem({required this.activity, required this.task, required this.vision});
  final Activity activity;
  final TodayTask task;
  final TodayVision vision;
  factory TodayItem.fromJson(Json json) => TodayItem(
    activity: Activity.fromJson(json['activity'] as Json),
    task: TodayTask.fromJson(json['task'] as Json),
    vision: TodayVision.fromJson(json['vision'] as Json),
  );
}
