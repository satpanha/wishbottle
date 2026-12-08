import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../profile_state.dart';

class ProfileStreaks extends StatelessWidget {
  const ProfileStreaks({super.key, required this.state});
  final ProfileState state;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _cards(context, constraints.maxWidth),
  );

  Widget _cards(BuildContext context, double width) {
    final stacked = stacksCards(context);
    final cardWidth = stacked ? width : (width - AppSpacing.s12) / 2;
    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      children: [
        _card(
          'Current streak',
          state.user.currentStreak,
          AppColors.amberDark,
          cardWidth,
        ),
        _card(
          'Longest streak',
          state.user.longestStreak,
          AppColors.primaryDark,
          cardWidth,
        ),
      ],
    );
  }

  Widget _card(String label, int days, Color color, double width) => SizedBox(
    width: width,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.local_fire_department_outlined, color: color),
          Text('$days days', style: AppTextStyles.profileName),
          Text(label, style: AppTextStyles.meta),
        ],
      ),
    ),
  );
}
