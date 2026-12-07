import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_tab_navigation.dart';
import '../../domain/home_snapshot.dart';
import '../widgets/bottle_list.dart';
import '../widgets/today_list.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: _appBar(context, ref),
    bottomNavigationBar: const AppTabNavigation(current: AppTab.home),
    body: _body(context, ref),
  );

  AppBar _appBar(BuildContext context, WidgetRef ref) => AppBar(
    title: const Text('Wish Bottle'),
    actions: [
      TextButton(
        onPressed: () => context.go('/visions/new'),
        child: const Text('Create vision'),
      ),
      TextButton(
        onPressed: ref.read(authViewModelProvider).logout,
        child: const Text('Log out'),
      ),
    ],
  );

  Widget _body(BuildContext context, WidgetRef ref) => SafeArea(
    child: AsyncValueView<HomeSnapshot>(
      value: ref.watch(homeStateProvider),
      onRetry: ref.read(homeViewModelProvider).refresh,
      builder: (home) => RefreshIndicator(
        onRefresh: ref.read(homeViewModelProvider).refresh,
        child: _content(context, home),
      ),
    ),
  );

  Widget _content(BuildContext context, HomeSnapshot home) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(24),
    children: [
      Text(
        'One small step at a time, ${home.user.name}.',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      _stats(context, home),
      const SizedBox(height: 16),
      Text('Your bottles', style: Theme.of(context).textTheme.headlineSmall),
      BottleList(visions: home.visions),
      const SizedBox(height: 24),
      TodayList(today: home.today),
    ],
  );

  Widget _stats(BuildContext context, HomeSnapshot home) => Wrap(
    spacing: 12,
    children: [
      Chip(
        avatar: const Icon(Icons.local_fire_department_outlined),
        label: Text('${home.user.currentStreak}-day streak'),
      ),
      _profileChip(context, home),
    ],
  );

  Widget _profileChip(BuildContext context, HomeSnapshot home) => ActionChip(
    tooltip: 'View profile',
    avatar: const Icon(Icons.star_outline),
    label: Text('Level ${home.user.level}'),
    onPressed: () => context.push('/profile'),
  );
}
