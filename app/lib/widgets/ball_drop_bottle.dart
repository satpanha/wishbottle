import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/constants.dart';
import '../features/complete/domain/constants.dart';
import '../features/home/presentation/widgets/bottle_widget.dart';
import '../features/vision/domain/bottle.dart';

class BallDropBottle extends StatelessWidget {
  const BallDropBottle({super.key, required this.bottle, required this.animation});
  final Bottle bottle;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final motion = MediaQuery.disableAnimationsOf(context)
        ? const AlwaysStoppedAnimation<double>(1)
        : animation;
    return SizedBox(
      width: bottleWidth * detailBottleScale,
      height: bottleHeight * detailBottleScale,
      child: FittedBox(
        child: AnimatedBuilder(animation: motion, builder: _frame),
      ),
    );
  }

  Widget _frame(BuildContext context, Widget? child) {
    final falling = animation.value < 1 && bottle.balls > 0;
    final settled = Bottle(
      color: bottle.color,
      capacity: bottle.capacity,
      balls: falling ? bottle.balls - 1 : bottle.balls,
      isFull: bottle.isFull,
    );
    return SizedBox(
      width: bottleWidth,
      height: bottleHeight,
      child: Stack(
        children: [
          BottleWidget(bottle: settled),
          if (falling) _ball(),
        ],
      ),
    );
  }

  Widget _ball() {
    final index = (bottle.balls - 1).clamp(0, bottleDisplayCapacity - 1);
    final spacing = bottleWidth * .12;
    final rowSpacing = bottleHeight * .5 / bottleRows;
    final radius = math.min(spacing, rowSpacing) * .42;
    final target = Offset(
      bottleWidth * .2 + (index % bottleColumns) * spacing,
      bottleHeight * .9 - (index ~/ bottleColumns) * rowSpacing,
    );
    final progress = Curves.bounceOut.transform(animation.value);
    final x = bottleWidth / 2 + (target.dx - bottleWidth / 2) * progress;
    final y = target.dy * progress;
    return Positioned(
      key: const ValueKey('falling-ball'),
      left: x - radius,
      top: y - radius,
      child: _dot(radius),
    );
  }

  Widget _dot(double radius) => Container(
    width: radius * 2,
    height: radius * 2,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.fromHex(bottle.color).withValues(alpha: .85),
    ),
  );
}
