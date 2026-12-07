import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_navigation.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../home/domain/home_snapshot.dart';
import '../../../home/presentation/widgets/bottle_widget.dart';
import '../../domain/vision_summary.dart';

class VisionsView extends ConsumerWidget {
  const VisionsView({super.key});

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
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.go('/visions/new'),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New vision'),
    ),
    bottomNavigationBar: const AppBottomNavigation(currentTab: AppTab.visions),
  );

  Widget _content(BuildContext context, HomeSnapshot home) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
    children: [
      Text('Your visions', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      const Text(
        'Every wish starts with one small step. Keep your goals close.',
        style: TextStyle(color: WishBottleColors.muted),
      ),
      const SizedBox(height: 20),
      if (home.visions.isEmpty) _empty(context),
      for (final vision in home.visions) _VisionCard(vision: vision),
    ],
  );

  Widget _empty(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: WishBottleColors.lavender,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.local_drink_outlined, size: 36, color: WishBottleColors.darkPurple),
        const SizedBox(height: 12),
        Text('Your first wish is waiting.', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        const Text('Choose something meaningful. We will help you turn it into small steps.'),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => context.go('/visions/new'),
          child: const Text('Create my first vision'),
        ),
      ],
    ),
  );
}

class _VisionCard extends StatelessWidget {
  const _VisionCard({required this.vision});
  final VisionSummary vision;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: WishBottleColors.border, width: 2),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.go('/visions/${Uri.encodeComponent(vision.id)}'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            BottleWidget(bottle: vision.bottle),
            const SizedBox(width: 14),
            Expanded(child: _details(context)),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );

  Widget _details(BuildContext context) {
    final capacity = vision.bottle.capacity;
    final progress = capacity == 0 ? 0.0 : vision.bottle.balls / capacity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          vision.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        Text(
          vision.status == 'completed' ? 'Bottle complete' : 'Target: ${vision.targetDate}',
          style: const TextStyle(color: WishBottleColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 6),
        Text('${vision.bottle.balls} / $capacity balls'),
      ],
    );
  }
}
