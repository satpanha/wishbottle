import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_tab_navigation.dart';
import '../profile_state.dart';
import '../widgets/profile_badge_grid.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_streaks.dart';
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
        loadingMessage: 'Loading your profile',
        onRetry: ref.read(profileViewModelProvider).refresh,
        builder: (state) => RefreshIndicator(
          onRefresh: ref.read(profileViewModelProvider).refresh,
          child: _content(context, ref, state),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref, ProfileState state) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(24),
    children: [
      ProfileHeader(state: state),
      const SizedBox(height: AppSpacing.s16),
      ProfileStreaks(state: state),
      const SizedBox(height: AppSpacing.s24),
      ProfileBadgeGrid(badges: state.badges),
      const ReminderTile(),
      if (state.error != null) Text(state.error!),
      const SizedBox(height: AppSpacing.s24),
      PrimaryButton(
        label: 'Log out',
        isLoading: state.isLoggingOut,
        onPressed: ref.read(profileViewModelProvider).logout,
      ),
    ],
  );
}
