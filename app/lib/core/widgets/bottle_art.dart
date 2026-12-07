import 'package:material_ui/material_ui.dart';

import '../../features/vision/domain/bottle.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/constants.dart';

/// The cute bottle from the mock, filled in proportion to completed balls.
class BottleArt extends StatelessWidget {
  const BottleArt({
    super.key,
    required this.bottle,
    this.width = bottleWidth,
    this.height = bottleHeight,
    this.fill,
    this.decorative = false,
  });

  factory BottleArt.mascot({Key? key}) => BottleArt(
    key: key,
    bottle: Bottle(
      color: AppColors.sky.toARGB32().toRadixString(16),
      capacity: 0,
      balls: 0,
      isFull: false,
    ),
    width: AppSizes.mascotWidth,
    height: AppSizes.mascotHeight,
    fill: .4,
    decorative: true,
  );
  final Bottle bottle;
  final double width, height;
  final double? fill;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final art = SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BottlePainter(
          bottle: bottle,
          liquid: AppColors.fromHex(bottle.color),
          fill: fill,
        ),
      ),
    );
    if (decorative) return ExcludeSemantics(child: art);
    return Semantics(label: '${bottle.balls} of ${bottle.capacity} balls', child: art);
  }
}

class _BottlePainter extends CustomPainter {
  const _BottlePainter({required this.bottle, required this.liquid, this.fill});
  final Bottle bottle;
  final Color liquid;
  final double? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final body = _body(size);
    canvas.drawPath(body, Paint()..color = AppColors.surface);
    _fill(canvas, size, body);
    canvas.drawPath(
      body,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.borderWidth,
    );
    _cap(canvas, size);
    _face(canvas, size);
  }

  Path _body(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(w * .4, h * .0875)
      ..lineTo(w * .6, h * .0875)
      ..lineTo(w * .6, h * .175)
      ..cubicTo(w * .6, h * .2125, w * .783, h * .2625, w * .783, h * .3875)
      ..lineTo(w * .783, h * .825)
      ..quadraticBezierTo(w * .783, h * .925, w * .65, h * .925)
      ..lineTo(w * .35, h * .925)
      ..quadraticBezierTo(w * .217, h * .925, w * .217, h * .825)
      ..lineTo(w * .217, h * .3875)
      ..cubicTo(w * .217, h * .2625, w * .4, h * .2125, w * .4, h * .175)
      ..close();
  }

  void _fill(Canvas canvas, Size size, Path body) {
    final fraction = _fraction;
    if (fraction == 0) return;
    final top = size.height * (.925 - (.925 - .3875) * fraction);
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(Rect.fromLTRB(0, top, size.width, size.height), Paint()..color = liquid);
    canvas.restore();
  }

  void _cap(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .366, size.height * .019, size.width * .267, size.height * .075),
      Radius.circular(size.width * .03),
    ),
    Paint()..color = AppColors.gold,
  );

  void _face(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = liquid.computeLuminance() < .25 ? AppColors.surface : AppColors.ink;
    final radius = size.width * .042;
    final eyes = [size.width * .4, size.width * .6];
    for (final x in eyes) {
      canvas.drawCircle(Offset(x, size.height * .525), radius, paint);
    }
    _smile(canvas, size, paint);
  }

  void _smile(Canvas canvas, Size size, Paint paint) {
    final smile = Path()
      ..moveTo(size.width * .433, size.height * .6125)
      ..quadraticBezierTo(
        size.width * .5,
        size.height * .6625,
        size.width * .567,
        size.height * .6125,
      );
    canvas.drawPath(
      smile,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .033
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BottlePainter old) =>
      old.liquid != liquid ||
      old.fill != fill ||
      old.bottle.balls != bottle.balls ||
      old.bottle.capacity != bottle.capacity ||
      old.bottle.color != bottle.color ||
      old.bottle.isFull != bottle.isFull;

  double get _fraction {
    final computed = bottle.capacity == 0 ? 0.0 : bottle.balls / bottle.capacity;
    return (fill ?? computed).clamp(0.0, 1.0);
  }
}
