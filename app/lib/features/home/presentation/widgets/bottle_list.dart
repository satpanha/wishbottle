import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/app_card.dart';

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
          height: _height(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: visions.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s12),
            itemBuilder: (context, index) => _card(context, visions[index]),
          ),
        );

  Widget _card(BuildContext context, VisionSummary vision) => SizedBox(
    width: AppSizes.bottleCardWidth,
    child: AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      onTap: () => context.go('/visions/${Uri.encodeComponent(vision.id)}'),
      child: _summary(vision),
    ),
  );

  double _height(BuildContext context) =>
      bottleHeight +
      AppSpacing.s36 +
      MediaQuery.textScalerOf(context).scale(AppSizes.bottleCardTextHeight);

  Widget _summary(VisionSummary vision) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      BottleWidget(bottle: vision.bottle),
      const SizedBox(height: AppSpacing.s8),
      Text(vision.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.body),
      const SizedBox(height: AppSpacing.s4),
      Text('${vision.bottle.balls} / ${vision.bottle.capacity} balls', style: AppTextStyles.meta),
    ],
  );
}
