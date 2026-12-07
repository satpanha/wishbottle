import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../today/domain/today_item.dart';
import '../../../today/domain/today_result.dart';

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
      Text('Today', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(_summary, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 12),
      _progress,
      const SizedBox(height: 12),
      if (widget.today.items.isEmpty) _emptyState,
      for (final item in widget.today.items) _item(item),
    ],
  );

  String get _summary =>
      '${widget.today.completedToday} of ${widget.today.totalToday} steps completed · ${widget.today.date}';

  Widget get _progress => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: LinearProgressIndicator(
      minHeight: 10,
      value: widget.today.totalToday == 0
          ? 0
          : widget.today.completedToday / widget.today.totalToday,
    ),
  );

  Widget get _emptyState => const Padding(
    padding: EdgeInsets.symmetric(vertical: 20),
    child: Text(
      'There is nothing waiting today. Take a breath; you can begin again whenever you’re ready.',
    ),
  );

  Widget _item(TodayItem item) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xffe5e5e5), width: 2),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: const CircleAvatar(
        backgroundColor: Color(0xffede9ff),
        child: Icon(Icons.check_rounded, color: Color(0xff4b32b8)),
      ),
      title: Text(
        item.activity.title,
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      subtitle: Text(
        '${item.vision.title} · ${item.task.title} · ${item.activity.estimatedMinutes} min',
      ),
      trailing: IconButton(
        tooltip: 'Complete ${item.activity.title}',
        onPressed: _opening ? null : () => _open(item),
        icon: const Icon(Icons.play_circle_outline_rounded),
      ),
    ),
  );

  Future<void> _open(TodayItem item) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await context.push(
        '/visions/${Uri.encodeComponent(item.vision.id)}',
        extra: item.activity,
      );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }
}
