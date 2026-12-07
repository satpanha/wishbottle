import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

enum AppTab { home, visions, profile }

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.currentTab});
  final AppTab currentTab;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: WishBottleColors.border, width: 2)),
      ),
      child: Row(
        children: [
          _item(context, AppTab.home, 'Home', Icons.home_rounded, '/'),
          _item(context, AppTab.visions, 'Visions', Icons.auto_awesome_rounded, '/visions'),
          _item(context, AppTab.profile, 'Profile', Icons.person_rounded, '/profile'),
        ],
      ),
    ),
  );

  Widget _item(
    BuildContext context,
    AppTab tab,
    String label,
    IconData icon,
    String route,
  ) {
    final selected = currentTab == tab;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: selected ? null : () => context.go(route),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: selected ? WishBottleColors.lavender : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: selected
                  ? Border.all(color: WishBottleColors.purple, width: 2)
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? WishBottleColors.darkPurple : WishBottleColors.muted,
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? WishBottleColors.darkPurple : WishBottleColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
