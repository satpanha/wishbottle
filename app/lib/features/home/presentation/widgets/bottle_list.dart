import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../vision/domain/vision_summary.dart';
import 'bottle_widget.dart';

class BottleList extends StatelessWidget {
  const BottleList({super.key, required this.visions});
  final List<VisionSummary> visions;

  @override
  Widget build(BuildContext context) => visions.isEmpty
      ? const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text(
            'Your first bottle starts with a wish. A small goal is a lovely place to begin.',
          ),
        )
      : SizedBox(
          height: 236,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: visions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _card(context, visions[index]),
          ),
        );

  Widget _card(BuildContext context, VisionSummary vision) => SizedBox(
    width: 176,
    child: Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xffe5e5e5), width: 2),
      ),
      child: InkWell(
        onTap: () => context.go('/visions/${Uri.encodeComponent(vision.id)}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BottleWidget(bottle: vision.bottle),
              Text(
                vision.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              _progress(context, vision),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _progress(BuildContext context, VisionSummary vision) {
    final capacity = vision.bottle.capacity;
    final progress = capacity == 0 ? 0.0 : vision.bottle.balls / capacity;
    return Column(
      children: [
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 6),
        Text('${vision.bottle.balls} / $capacity balls'),
      ],
    );
  }
}
