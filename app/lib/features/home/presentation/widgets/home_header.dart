import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_pill.dart';
import '../../../auth/domain/user.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.user});
  final User user;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(spacing: AppSpacing.s8, runSpacing: AppSpacing.s8, children: _pills),
      const SizedBox(height: AppSpacing.s20),
      Text(
        'One small step at a time, ${user.name}.',
        style: AppTextStyles.greeting,
      ),
    ],
  );

  List<Widget> get _pills => [
    AppPill(
      icon: Icons.local_fire_department_outlined,
      label: '${user.currentStreak}-day streak',
      color: AppColors.amberDark,
      iconColor: AppColors.amber,
    ),
    AppPill(
      icon: Icons.star_outline,
      label: 'Level ${user.level}',
      color: AppColors.primaryDark,
      iconColor: AppColors.primary,
    ),
    AppPill(
      icon: Icons.water_drop_outlined,
      label: '${user.xp} XP',
      color: AppColors.skyDark,
      iconColor: AppColors.sky,
    ),
  ];
}
