import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';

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

  Widget _mission(Mission mission) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
    child: AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        key: PageStorageKey(mission.id),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(mission.title, style: AppTextStyles.cardTitle),
        subtitle: Text(
          '${mission.startDate} – ${mission.endDate}\n${mission.description}',
          style: AppTextStyles.meta,
        ),
        children: [
          _actions(PlanEntry.mission(mission)),
          for (final task in mission.tasks) _task(task),
        ],
      ),
    ),
  );

  Widget _task(Task task) => ExpansionTile(
    key: PageStorageKey(task.id),
    title: Text(task.title, style: AppTextStyles.field),
    subtitle: Text('Due ${task.dueDate}\n${task.description}', style: AppTextStyles.meta),
    children: [
      _actions(PlanEntry.task(task)),
      for (final activity in task.activities) _activity(activity),
    ],
  );

  Widget _activity(Activity activity) => Padding(
    padding: const EdgeInsets.all(AppSpacing.s16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _activityTitle(activity),
        const SizedBox(height: AppSpacing.s4),
        Text('${activity.estimatedMinutes} min', style: AppTextStyles.meta),
        Align(alignment: Alignment.centerRight, child: _actions(PlanEntry.activity(activity))),
      ],
    ),
  );

  Widget _activityTitle(Activity activity) => Row(
    children: [
      Icon(activity.completedAt == null ? Icons.circle_outlined : Icons.check_circle_outline),
      const SizedBox(width: AppSpacing.s8),
      Expanded(child: Text(activity.title, style: AppTextStyles.body)),
    ],
  );

  Widget _actions(PlanEntry entry) => PlanEntryActions(entry: entry, visionId: visionId);
}
