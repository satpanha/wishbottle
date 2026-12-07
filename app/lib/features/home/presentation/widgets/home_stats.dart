import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/user.dart';

class HomeStats extends StatelessWidget {
  const HomeStats({super.key, required this.user});
  final User user;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _pill(Icons.local_fire_department_rounded, '${user.currentStreak}-day streak', WishBottleColors.orange),
      _pill(Icons.star_rounded, 'Level ${user.level}', WishBottleColors.darkPurple),
      _pill(Icons.bolt_rounded, '${user.xp} XP', WishBottleColors.darkBlue),
    ],
  );

  Widget _pill(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: WishBottleColors.border, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900)),
      ],
    ),
  );
}
