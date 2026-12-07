import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/bottle_art.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../vision/domain/bottle.dart';

class FirstBottleCard extends StatelessWidget {
  const FirstBottleCard({super.key, required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s18),
    decoration: _decoration,
    child: Row(
      children: [
        _mascot,
        const SizedBox(width: AppSpacing.s16),
        Expanded(child: _message),
      ],
    ),
  );

  BoxDecoration get _decoration => BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(AppRadii.hero),
    boxShadow: AppShadows.hero,
  );

  Widget get _mascot => BottleArt(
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

  Widget get _message => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Your first bottle',
        style: AppTextStyles.cardTitle.copyWith(color: AppColors.surface),
      ),
      const SizedBox(height: AppSpacing.s4),
      Text(
        'Your first bottle starts with a wish. A small goal is a lovely place to begin.',
        style: AppTextStyles.body.copyWith(color: AppColors.surface),
      ),
      const SizedBox(height: AppSpacing.s12),
      PrimaryButton.secondary(label: 'Make a wish', onPressed: onCreate),
    ],
  );
}
