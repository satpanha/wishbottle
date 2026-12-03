import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../today/domain/today_result.dart';
import '../../../today/domain/today_item.dart';

class TodayList extends StatefulWidget {
  const TodayList({super.key, required this.today});
  final TodayResult today;

  @override
  State<TodayList> createState() => _TodayListState();
}

class _TodayListState extends State<TodayList> {
  bool _opening = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Today', style: Theme.of(context).textTheme.headlineSmall),
      Text(
        '${widget.today.completedToday} of ${widget.today.totalToday} steps completed · ${widget.today.date}',
      ),
      if (widget.today.items.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'There is nothing waiting today. Take a breath; you can begin again whenever you’re ready.',
          ),
        ),
      for (final item in widget.today.items) _item(item),
    ],
  );

  Widget _item(TodayItem item) => Card(
    child: ListTile(
      leading: const Icon(Icons.circle_outlined),
      title: Text(item.activity.title),
      subtitle: Text(
        '${item.vision.title} · ${item.task.title} · ${item.activity.estimatedMinutes} min',
      ),
      trailing: IconButton(
        tooltip: 'Complete ${item.activity.title}',
        onPressed: _opening ? null : () => _open(item),
        icon: const Icon(Icons.check_circle_outline),
      ),
    ),
  );

  Future<void> _open(TodayItem item) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await context.push('/visions/${Uri.encodeComponent(item.vision.id)}', extra: item.activity);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }
}
