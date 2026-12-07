import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_bottom_nav.dart';

class AppTabNavigation extends StatelessWidget {
  const AppTabNavigation({super.key, required this.current});
  final AppTab current;

  @override
  Widget build(BuildContext context) => AppBottomNav(
    current: current,
    onSelect: (tab) {
      if (tab == current) return;
      context.go(switch (tab) {
        AppTab.home => '/',
        AppTab.visions => '/visions',
        AppTab.profile => '/profile',
      });
    },
  );
}
