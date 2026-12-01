import '../../../core/utils/json.dart';
import 'activity.dart';

class Task {
  Task({
    required this.id,
    required this.missionId,
    required this.title,
    required this.description,
    required this.position,
    required this.dueDate,
    required this.completedAt,
    required List<Activity> activities,
  }) : activities = List.unmodifiable(activities);
  final String id, missionId, title, description, dueDate;
  final int position;
  final String? completedAt;
  final List<Activity> activities;

  factory Task.fromJson(Json json) => Task(
    id: json['id'] as String,
    missionId: json['missionId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    position: json['position'] as int,
    dueDate: json['dueDate'] as String,
    completedAt: json['completedAt'] as String?,
    activities: parseList(json['activities'], Activity.fromJson),
  );
}
