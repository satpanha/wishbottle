import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_navigation.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../settings/presentation/widgets/reminder_tile.dart';
import '../profile_state.dart';
import '../widgets/profile_badge_grid.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: AsyncValueView<ProfileState>(
        value: ref.watch(profileStateProvider),
        onRetry: ref.read(profileViewModelProvider).refresh,
        builder: (state) => RefreshIndicator(
          onRefresh: ref.read(profileViewModelProvider).refresh,
          child: _content(context, ref, state),
        ),
      ),
    ),
    bottomNavigationBar: const AppBottomNavigation(currentTab: AppTab.profile),
  );

  Widget _content(BuildContext context, WidgetRef ref, ProfileState state) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
    children: [
      _identity(context, state),
      const SizedBox(height: 22),
      _xp(context, state),
      const SizedBox(height: 18),
      _streaks(context, state),
      const SizedBox(height: 24),
      Text('Badges', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      ProfileBadgeGrid(badges: state.badges),
      const SizedBox(height: 20),
      const ReminderTile(),
      if (state.error != null) _error(state.error!),
      const SizedBox(height: 20),
      PrimaryButton(
        label: 'Log out',
        isLoading: state.isLoggingOut,
        onPressed: ref.read(profileViewModelProvider).logout,
      ),
    ],
  );

  Widget _identity(BuildContext context, ProfileState state) => Row(
    children: [
      CircleAvatar(
        radius: 36,
        backgroundColor: WishBottleColors.blue,
        foregroundColor: const Color(0xff062e47),
        child: Text(
          state.user.name.isEmpty ? '?' : state.user.name.substring(0, 1).toUpperCase(),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.user.name, style: Theme.of(context).textTheme.titleLarge),
            Text(
              'Level ${state.user.level}',
              style: const TextStyle(
                color: WishBottleColors.darkPurple,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _xp(BuildContext context, ProfileState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('XP', style: TextStyle(fontWeight: FontWeight.w900)),
          Text(
            '${state.user.xpIntoLevel} / ${state.user.xpForNextLevel} XP',
            key: const ValueKey('profile-xp-label'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          key: const ValueKey('profile-xp'),
          minHeight: 14,
          value: state.xpFraction,
        ),
      ),
    ],
  );

  Widget _streaks(BuildContext context, ProfileState state) => Row(
    children: [
      Expanded(
        child: _streakCard(
          context,
          Icons.local_fire_department_rounded,
          'Current streak: ${state.user.currentStreak} days',
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _streakCard(
          context,
          Icons.emoji_events_outlined,
          'Longest streak: ${state.user.longestStreak} days',
        ),
      ),
    ],
  );

  Widget _streakCard(BuildContext context, IconData icon, String label) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: WishBottleColors.field,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: WishBottleColors.border, width: 2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: WishBottleColors.orange),
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      ],
    ),
  );

  Widget _error(String message) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(message, style: const TextStyle(color: Color(0xffb3261e))),
  );
}
