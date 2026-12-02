import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/constants.dart';
import '../../../vision/domain/bottle.dart';

class BottleWidget extends StatelessWidget {
  const BottleWidget({super.key, required this.bottle});
  final Bottle bottle;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${bottle.balls} of ${bottle.capacity} balls',
    child: SizedBox(
      width: bottleWidth,
      height: bottleHeight,
      child: CustomPaint(painter: _BottlePainter(bottle)),
    ),
  );
}

class _BottlePainter extends CustomPainter {
  const _BottlePainter(this.bottle);
  final Bottle bottle;

  Color get color =>
      Color(int.tryParse(bottle.color.replaceFirst('#', 'ff'), radix: 16) ?? 0xff7772b5);

  @override
  void paint(Canvas canvas, Size size) {
    final outline = _outline(size);
    canvas.drawPath(outline, Paint()..color = color.withValues(alpha: 0.08));
    canvas.save();
    canvas.clipPath(outline);
    _balls(canvas, size);
    canvas.restore();
    canvas.drawPath(
      outline,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  Path _outline(Size size) => Path()
    ..moveTo(size.width * .35, size.height * .04)
    ..lineTo(size.width * .65, size.height * .04)
    ..lineTo(size.width * .65, size.height * .22)
    ..quadraticBezierTo(size.width * .9, size.height * .3, size.width * .9, size.height * .4)
    ..lineTo(size.width * .9, size.height * .88)
    ..quadraticBezierTo(size.width * .9, size.height * .96, size.width * .8, size.height * .96)
    ..lineTo(size.width * .2, size.height * .96)
    ..quadraticBezierTo(size.width * .1, size.height * .96, size.width * .1, size.height * .88)
    ..lineTo(size.width * .1, size.height * .4)
    ..quadraticBezierTo(size.width * .1, size.height * .3, size.width * .35, size.height * .22)
    ..close();

  void _balls(Canvas canvas, Size size) {
    final spacing = size.width * .12;
    final rowSpacing = size.height * .5 / bottleRows;
    final count = bottle.balls.clamp(0, bottleDisplayCapacity);
    final paint = Paint()..color = color.withValues(alpha: .85);
    for (var index = 0; index < count; index++) {
      final x = size.width * .2 + (index % bottleColumns) * spacing;
      final y = size.height * .9 - (index ~/ bottleColumns) * rowSpacing;
      canvas.drawCircle(Offset(x, y), math.min(spacing, rowSpacing) * .42, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BottlePainter oldDelegate) => oldDelegate.bottle != bottle;
}
