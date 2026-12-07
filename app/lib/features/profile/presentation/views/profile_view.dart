import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_tab_navigation.dart';
import '../profile_state.dart';
import '../widgets/profile_badge_grid.dart';
import '../../../settings/presentation/widgets/reminder_tile.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    bottomNavigationBar: const AppTabNavigation(current: AppTab.profile),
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
  );

  Widget _content(BuildContext context, WidgetRef ref, ProfileState state) =>
      ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          ..._progress(context, state),
          const SizedBox(height: 24),
          ProfileBadgeGrid(badges: state.badges),
          const ReminderTile(),
          if (state.error != null) Text(state.error!),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Log out',
            isLoading: state.isLoggingOut,
            onPressed: ref.read(profileViewModelProvider).logout,
          ),
        ],
      );

  List<Widget> _progress(BuildContext context, ProfileState state) => [
    Text(state.user.name, style: Theme.of(context).textTheme.headlineSmall),
    Text('Level ${state.user.level}'),
    LinearProgressIndicator(
      key: const ValueKey('profile-xp'),
      value: state.xpFraction,
    ),
    Text('${state.user.xpIntoLevel} / ${state.user.xpForNextLevel} XP'),
    Text('Current streak: ${state.user.currentStreak} days'),
    Text('Longest streak: ${state.user.longestStreak} days'),
  ];
}
