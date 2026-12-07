import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/activity.dart';
import '../../domain/mission.dart';
import '../../domain/task.dart';

class CompletablePlan extends StatelessWidget {
  const CompletablePlan({
    super.key,
    required this.missions,
    required this.onComplete,
    required this.isBusy,
  });
  final List<Mission> missions;
  final ValueChanged<Activity> onComplete;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (missions.isEmpty)
        const Text('Your next small step can wait. There is no work in this plan.'),
      for (final mission in missions) _mission(mission),
    ],
  );

  Widget _mission(Mission mission) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
    child: AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        key: PageStorageKey('detail-${mission.id}'),
        initiallyExpanded: true,
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(mission.title, style: AppTextStyles.cardTitle),
        subtitle: Text(mission.description, style: AppTextStyles.meta),
        children: [for (final task in mission.tasks) _task(task)],
      ),
    ),
  );

  Widget _task(Task task) => ExpansionTile(
    key: PageStorageKey('detail-${task.id}'),
    initiallyExpanded: true,
    title: Text(task.title, style: AppTextStyles.field),
    subtitle: Text('Due ${task.dueDate}'),
    children: [for (final activity in task.activities) _activity(activity)],
  );

  Widget _activity(Activity activity) => ListTile(
    title: Text(activity.title, style: AppTextStyles.body),
    subtitle: Text('${activity.estimatedMinutes} min'),
    trailing: IconButton(
      tooltip: activity.completedAt == null
          ? 'Complete ${activity.title}'
          : 'Completed ${activity.title}',
      onPressed: isBusy || activity.completedAt != null ? null : () => onComplete(activity),
      icon: Icon(activity.completedAt == null ? Icons.circle_outlined : Icons.check_circle),
    ),
  );
}
