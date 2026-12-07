import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/app_bottom_navigation.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/home_snapshot.dart';
import '../widgets/bottle_list.dart';
import '../widgets/home_hero_card.dart';
import '../widgets/home_stats.dart';
import '../widgets/today_list.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: AsyncValueView<HomeSnapshot>(
        value: ref.watch(homeStateProvider),
        onRetry: ref.read(homeViewModelProvider).refresh,
        builder: (home) => RefreshIndicator(
          onRefresh: ref.read(homeViewModelProvider).refresh,
          child: _content(context, home),
        ),
      ),
    ),
    bottomNavigationBar: const AppBottomNavigation(currentTab: AppTab.home),
  );

  Widget _content(BuildContext context, HomeSnapshot home) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
    children: [
      HomeStats(user: home.user),
      const SizedBox(height: 22),
      _greeting(context, home),
      const SizedBox(height: 16),
      HomeHeroCard(
        vision: home.visions.isEmpty ? null : home.visions.first,
        onPressed: () => _openFirstWish(context, home),
      ),
      const SizedBox(height: 24),
      _sectionHeader(context),
      BottleList(visions: home.visions),
      const SizedBox(height: 24),
      TodayList(today: home.today),
    ],
  );

  Widget _greeting(BuildContext context, HomeSnapshot home) => Row(
    children: [
      Expanded(
        child: Text(
          'One small step at a time, ${home.user.name}.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1.2,
          ),
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton(
        onPressed: () => context.go('/visions/new'),
        child: const Text('Create vision'),
      ),
    ],
  );

  Widget _sectionHeader(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('Your bottles', style: Theme.of(context).textTheme.titleLarge),
      TextButton(
        onPressed: () => context.go('/visions'),
        child: const Text('See all'),
      ),
    ],
  );

  void _openFirstWish(BuildContext context, HomeSnapshot home) {
    if (home.visions.isEmpty) {
      context.go('/visions/new');
      return;
    }
    context.go('/visions/${Uri.encodeComponent(home.visions.first.id)}');
  }
}
