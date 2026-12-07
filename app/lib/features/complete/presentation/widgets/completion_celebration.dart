import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../profile/presentation/widgets/celebration_badges.dart';
import '../../domain/complete_result.dart';

class CompletionCelebration extends StatelessWidget {
  const CompletionCelebration({
    super.key,
    required this.message,
    required this.result,
    required this.shareAction,
  });
  final String message;
  final CompleteResult result;
  final Widget shareAction;

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: const Icon(Icons.celebration_outlined, color: AppColors.primaryDark),
    title: Semantics(header: true, child: Text(message, style: AppTextStyles.profileName)),
    scrollable: true,
    content: _content(),
    actions: [
      shareAction,
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Keep going')),
    ],
  );

  Widget _content() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Look at the progress you made, one small step at a time.'),
      if (result.newBadges.isNotEmpty) CelebrationBadges(badges: result.newBadges),
    ],
  );
}
