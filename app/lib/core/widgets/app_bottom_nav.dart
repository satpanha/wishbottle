import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

enum AppTab { home, visions, profile }

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
  });
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? AppMotion.none
        : AppMotion.standard;
    final horizontalInset = MediaQuery.sizeOf(context).width < 360
        ? 0.0
        : AppSpacing.s16;
    return _bar(duration, horizontalInset);
  }

  Widget _bar(Duration duration, double horizontalInset) => Material(
    color: AppColors.surface,
    child: Container(
      decoration: const BoxDecoration(border: Border(top: AppBorder.side)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalInset,
            AppSpacing.s8,
            horizontalInset,
            AppSpacing.s14,
          ),
          child: Row(
            children: [for (final tab in AppTab.values) _item(tab, duration)],
          ),
        ),
      ),
    ),
  );

  Widget _item(AppTab tab, Duration duration) {
    final selected = tab == current;
    final color = selected ? AppColors.primaryDark : AppColors.inkMuted;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        child: Semantics(
          button: true,
          selected: selected,
          child: Tooltip(
            message: _label(tab),
            child: _button(tab, selected, color, duration),
          ),
        ),
      ),
    );
  }

  Widget _button(AppTab tab, bool selected, Color color, Duration duration) =>
      InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        focusColor: AppColors.primaryTint,
        onTap: () => onSelect(tab),
        child: AnimatedContainer(
          duration: duration,
          constraints: const BoxConstraints(minHeight: AppSizes.navItemHeight),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
          decoration: _decoration(selected),
          child: _content(tab, color),
        ),
      );

  BoxDecoration _decoration(bool selected) => BoxDecoration(
    color: selected ? AppColors.primaryTint : AppColors.transparent,
    borderRadius: BorderRadius.circular(AppRadii.pill),
    border: Border.all(
      color: selected ? AppColors.primary : AppColors.transparent,
      width: AppSizes.borderWidth,
    ),
  );

  Widget _content(AppTab tab, Color color) => Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(_icon(tab), size: AppSizes.navIcon, color: color),
      const SizedBox(height: AppSpacing.s2),
      Text(_label(tab), style: AppTextStyles.navLabel.copyWith(color: color)),
    ],
  );

  IconData _icon(AppTab tab) => switch (tab) {
    AppTab.home => Icons.home_outlined,
    AppTab.visions => Icons.adjust,
    AppTab.profile => Icons.person_outline,
  };

  String _label(AppTab tab) => switch (tab) {
    AppTab.home => 'Home',
    AppTab.visions => 'Visions',
    AppTab.profile => 'Profile',
  };
}
