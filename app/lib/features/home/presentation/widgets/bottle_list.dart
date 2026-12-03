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
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'Your first bottle starts with a wish. A small goal is a lovely place to begin.',
          ),
        )
      : SizedBox(
          height: 242,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: visions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _card(context, visions[index]),
          ),
        );

  Widget _card(BuildContext context, VisionSummary vision) => SizedBox(
    width: 180,
    child: Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.go('/visions/${Uri.encodeComponent(vision.id)}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              BottleWidget(bottle: vision.bottle),
              Text(
                vision.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text('${vision.bottle.balls} / ${vision.bottle.capacity} balls'),
            ],
          ),
        ),
      ),
    ),
  );
}
