import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/bottle_art.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.isRegister, this.compact = false});
  final bool isRegister;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (compact)
        SizedBox(
          height: 60,
          child: Transform.scale(scale: .48, child: BottleArt.mascot()),
        )
      else
        BottleArt.mascot(),
      const SizedBox(height: AppSpacing.s8),
      Text(
        isRegister ? 'Start with one small step' : 'Welcome back',
        style: AppTextStyles.authTitle,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.s8),
      const Text(
        'Wish Bottle · One small step at a time.',
        style: AppTextStyles.bodyMuted,
        textAlign: TextAlign.center,
      ),
    ],
  );
}
