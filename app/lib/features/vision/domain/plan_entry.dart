import 'activity.dart';
import 'mission.dart';
import 'task.dart';
import 'vision.dart';

enum PlanKind { visions, missions, tasks, activities }

class PlanEntry {
  const PlanEntry({
    required this.kind,
    required this.id,
    required this.title,
    this.description,
    this.date,
    this.minutes,
  });
  final PlanKind kind;
  final String id, title;
  final String? description, date;
  final int? minutes;

  factory PlanEntry.vision(Vision value) => PlanEntry(
    kind: PlanKind.visions,
    id: value.id,
    title: value.title,
    description: value.description,
    date: value.targetDate,
  );
  factory PlanEntry.mission(Mission value) => PlanEntry(
    kind: PlanKind.missions,
    id: value.id,
    title: value.title,
    description: value.description,
  );
  factory PlanEntry.task(Task value) => PlanEntry(
    kind: PlanKind.tasks,
    id: value.id,
    title: value.title,
    description: value.description,
    date: value.dueDate,
  );
  factory PlanEntry.activity(Activity value) => PlanEntry(
    kind: PlanKind.activities,
    id: value.id,
    title: value.title,
    minutes: value.estimatedMinutes,
  );

  String get dateLabel =>
      kind == PlanKind.visions ? 'Target date (YYYY-MM-DD)' : 'Due date (YYYY-MM-DD)';

  PlanEntry copyWith({String? title, String? description, String? date, int? minutes}) => PlanEntry(
    kind: kind,
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    date: date ?? this.date,
    minutes: minutes ?? this.minutes,
  );
}
