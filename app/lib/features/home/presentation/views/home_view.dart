import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_tab_navigation.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/home_snapshot.dart';
import '../widgets/bottle_list.dart';
import '../widgets/today_list.dart';
import '../widgets/home_header.dart';
import '../widgets/first_bottle_card.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: _appBar(context, ref),
    bottomNavigationBar: const AppTabNavigation(current: AppTab.home),
    body: _body(context, ref),
  );

  AppBar _appBar(BuildContext context, WidgetRef ref) =>
      AppBar(title: const Text('Wish Bottle'), actions: _actions(context, ref));

  List<Widget> _actions(BuildContext context, WidgetRef ref) {
    final compact =
        MediaQuery.sizeOf(context).width < 400 || MediaQuery.textScalerOf(context).scale(1) > 1.3;
    void create() => context.go('/visions/new');
    void logout() => ref.read(authViewModelProvider).logout();
    if (!compact) {
      return [
        TextButton(onPressed: create, child: const Text('Create vision')),
        TextButton(onPressed: logout, child: const Text('Log out')),
      ];
    }
    return [
      IconButton(tooltip: 'Create vision', onPressed: create, icon: const Icon(Icons.add)),
      IconButton(tooltip: 'Log out', onPressed: logout, icon: const Icon(Icons.logout)),
    ];
  }

  Widget _body(BuildContext context, WidgetRef ref) => SafeArea(
    child: AsyncValueView<HomeSnapshot>(
      value: ref.watch(homeStateProvider),
      loadingMessage: 'Loading your bottles and today’s steps',
      onRetry: ref.read(homeViewModelProvider).refresh,
      builder: (home) => RefreshIndicator(
        onRefresh: ref.read(homeViewModelProvider).refresh,
        child: _content(context, home),
      ),
    ),
  );

  Widget _content(BuildContext context, HomeSnapshot home) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(AppSpacing.s20),
    children: [
      HomeHeader(user: home.user),
      const SizedBox(height: AppSpacing.s24),
      if (home.visions.isEmpty)
        FirstBottleCard(onCreate: () => context.go('/visions/new'))
      else ...[
        const SectionHeader(title: 'Your bottles'),
        const SizedBox(height: AppSpacing.s12),
        BottleList(visions: home.visions),
      ],
      const SizedBox(height: AppSpacing.s24),
      TodayList(today: home.today),
      if (home.visions.isEmpty) _start(context),
    ],
  );

  Widget _start(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s22),
    child: Column(
      children: [
        const AppCard(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
          child: Text('START HERE', style: AppTextStyles.link),
        ),
        const SizedBox(height: AppSpacing.s22),
        DecoratedBox(
          decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.activeNode),
          child: _startButton(context),
        ),
      ],
    ),
  );

  Widget _startButton(BuildContext context) => IconButton.filled(
    tooltip: 'Start here',
    onPressed: () => context.go('/visions/new'),
    icon: const Icon(Icons.star_outline),
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AppSizes.pathNode),
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surface,
      shape: const CircleBorder(),
    ),
  );
}
