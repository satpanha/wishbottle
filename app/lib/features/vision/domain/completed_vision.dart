import '../../complete/domain/complete_result.dart';
import 'bottle.dart';
import 'mission.dart';
import 'task.dart';
import 'vision.dart';
import 'vision_summary.dart';

Vision completedVision(Vision vision, CompleteResult result) => Vision(
  summary: _summary(vision, result),
  missions: vision.missions.map((mission) => _mission(mission, result)).toList(),
);

VisionSummary _summary(Vision vision, CompleteResult result) => VisionSummary(
  id: vision.id,
  title: vision.title,
  description: vision.description,
  targetDate: vision.targetDate,
  status: result.bottle.justFilled ? 'completed' : vision.status,
  feasibility: vision.feasibility,
  bottle: Bottle(
    color: vision.bottle.color,
    capacity: result.bottle.capacity,
    balls: result.bottle.balls,
    isFull: result.bottle.isFull,
  ),
  overdueTaskCount: vision.overdueTaskCount,
  createdAt: vision.createdAt,
);

Mission _mission(Mission mission, CompleteResult result) => Mission(
  id: mission.id,
  visionId: mission.visionId,
  title: mission.title,
  description: mission.description,
  position: mission.position,
  startDate: mission.startDate,
  endDate: mission.endDate,
  tasks: mission.tasks.map((task) => _task(task, result)).toList(),
);

Task _task(Task task, CompleteResult result) => Task(
  id: task.id,
  missionId: task.missionId,
  title: task.title,
  description: task.description,
  position: task.position,
  dueDate: task.dueDate,
  completedAt: task.id == result.activity.taskId && result.taskCompleted
      ? result.activity.completedAt
      : task.completedAt,
  activities: task.activities
      .map((activity) => activity.id == result.activity.id ? result.activity : activity)
      .toList(),
);
