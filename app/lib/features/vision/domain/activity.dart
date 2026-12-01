import '../../../core/utils/json.dart';

class Activity {
  const Activity({
    required this.id,
    required this.taskId,
    required this.title,
    required this.estimatedMinutes,
    required this.position,
    required this.completedAt,
  });
  final String id, taskId, title;
  final int estimatedMinutes, position;
  final String? completedAt;

  factory Activity.fromJson(Json json) => Activity(
    id: json['id'] as String,
    taskId: json['taskId'] as String,
    title: json['title'] as String,
    estimatedMinutes: json['estimatedMinutes'] as int,
    position: json['position'] as int,
    completedAt: json['completedAt'] as String?,
  );
}
