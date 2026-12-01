import '../../../core/utils/json.dart';
import 'task.dart';

class Mission {
  Mission({
    required this.id,
    required this.visionId,
    required this.title,
    required this.description,
    required this.position,
    required this.startDate,
    required this.endDate,
    required List<Task> tasks,
  }) : tasks = List.unmodifiable(tasks);
  final String id, visionId, title, description, startDate, endDate;
  final int position;
  final List<Task> tasks;

  factory Mission.fromJson(Json json) => Mission(
    id: json['id'] as String,
    visionId: json['visionId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    position: json['position'] as int,
    startDate: json['startDate'] as String,
    endDate: json['endDate'] as String,
    tasks: parseList(json['tasks'], Task.fromJson),
  );
}
