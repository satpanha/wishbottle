import 'package:material_ui/material_ui.dart';

import '../../../today/domain/today_result.dart';

class TodayList extends StatelessWidget {
  const TodayList({super.key, required this.today});
  final TodayResult today;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Today', style: Theme.of(context).textTheme.headlineSmall),
      Text('${today.completedToday} of ${today.totalToday} steps completed · ${today.date}'),
      if (today.items.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'There is nothing waiting today. Take a breath; you can begin again whenever you’re ready.',
          ),
        ),
      for (final item in today.items)
        Card(
          child: ListTile(
            leading: const Icon(Icons.circle_outlined),
            title: Text(item.activity.title),
            subtitle: Text(
              '${item.vision.title} · ${item.task.title} · ${item.activity.estimatedMinutes} min',
            ),
          ),
        ),
    ],
  );
}
