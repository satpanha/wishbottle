import 'package:material_ui/material_ui.dart';

import '../../domain/mission.dart';
import '../../domain/task.dart';
import '../../domain/activity.dart';
import '../../domain/plan_entry.dart';
import 'plan_entry_actions.dart';

class PlanTree extends StatelessWidget {
  const PlanTree({super.key, required this.missions, required this.visionId});
  final List<Mission> missions;
  final String visionId;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (missions.isEmpty)
        const Text('There are no missions in this plan. Your next small step can wait.'),
      for (final mission in missions) _mission(mission),
    ],
  );

  Widget _mission(Mission mission) => Card(
    child: ExpansionTile(
      key: PageStorageKey(mission.id),
      title: Text(mission.title),
      subtitle: Text('${mission.startDate} – ${mission.endDate}\n${mission.description}'),
      children: [
        _actions(PlanEntry.mission(mission)),
        for (final task in mission.tasks) _task(task),
      ],
    ),
  );

  Widget _task(Task task) => ExpansionTile(
    key: PageStorageKey(task.id),
    title: Text(task.title),
    subtitle: Text('Due ${task.dueDate}\n${task.description}'),
    children: [
      _actions(PlanEntry.task(task)),
      for (final activity in task.activities) _activity(activity),
    ],
  );

  Widget _activity(Activity activity) => ListTile(
    title: Text(activity.title),
    subtitle: Text('${activity.estimatedMinutes} min'),
    leading: Icon(
      activity.completedAt == null ? Icons.circle_outlined : Icons.check_circle_outline,
    ),
    trailing: _actions(PlanEntry.activity(activity)),
  );

  Widget _actions(PlanEntry entry) => PlanEntryActions(entry: entry, visionId: visionId);
}
