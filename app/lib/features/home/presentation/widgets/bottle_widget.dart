import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/bottle_art.dart';
import '../../../vision/domain/bottle.dart';

class BottleWidget extends StatelessWidget {
  const BottleWidget({super.key, required this.bottle});
  final Bottle bottle;

  @override
  Widget build(BuildContext context) => BottleArt(bottle: bottle);
}
