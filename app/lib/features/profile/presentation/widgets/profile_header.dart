import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../profile_state.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.state});
  final ProfileState state;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _avatar(),
            const SizedBox(width: AppSpacing.s16),
            _name(),
          ],
        ),
        const SizedBox(height: AppSpacing.s20),
        Text('Level ${state.user.level}', style: AppTextStyles.cardTitle),
        const SizedBox(height: AppSpacing.s8),
        _xpBar(),
        const SizedBox(height: AppSpacing.s4),
        Text('${state.user.xpIntoLevel} / ${state.user.xpForNextLevel} XP'),
      ],
    ),
  );

  Widget _avatar() => Container(
    width: AppSizes.avatar,
    height: AppSizes.avatar,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.sky,
      shape: BoxShape.circle,
      boxShadow: AppShadows.avatar,
    ),
    child: Text(_initial, style: AppTextStyles.avatar),
  );

  String get _initial {
    final name = state.user.name.trim();
    return name.isEmpty ? '?' : String.fromCharCode(name.runes.first);
  }

  Widget _name() => Expanded(child: Text(state.user.name, style: AppTextStyles.profileName));

  Widget _xpBar() => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadii.progress),
    child: SizedBox(
      height: AppSizes.xpBarHeight,
      child: LinearProgressIndicator(
        key: const ValueKey('profile-xp'),
        value: state.xpFraction,
        color: AppColors.gold,
        backgroundColor: AppColors.border,
        semanticsLabel: 'Experience progress',
        semanticsValue: '${state.user.xpIntoLevel}',
      ),
    ),
  );
}
