import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../vision/domain/bottle.dart';
import '../../../vision/domain/vision_summary.dart';
import 'bottle_widget.dart';

class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({super.key, required this.vision, required this.onPressed});
  final VisionSummary? vision;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
    decoration: BoxDecoration(
      color: WishBottleColors.purple,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(color: WishBottleColors.darkPurple, offset: Offset(0, 5), blurRadius: 0),
      ],
    ),
    child: Row(
      children: [
        Expanded(child: _copy(context)),
        SizedBox(
          width: 100,
          height: 128,
          child: Center(
            child: Transform.scale(
              scale: .78,
              child: BottleWidget(bottle: vision?.bottle ?? _emptyBottle),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _copy(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        vision == null ? 'Your first bottle' : 'Keep your wish moving',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        vision?.title ?? 'A small goal is a lovely place to begin.',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: WishBottleColors.darkPurple,
          minimumSize: const Size(120, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(vision == null ? 'Make a wish' : 'Continue'),
      ),
    ],
  );

  static const _emptyBottle = Bottle(
    color: '#ffffff',
    capacity: 1,
    balls: 0,
    isFull: false,
  );
}
