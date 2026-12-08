import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_tab_navigation.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/bottle_art.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../home/domain/home_snapshot.dart';
import '../../domain/vision_summary.dart';

class VisionsView extends ConsumerWidget {
  const VisionsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Visions')),
    bottomNavigationBar: const AppTabNavigation(current: AppTab.visions),
    body: SafeArea(
      child: AsyncValueView<HomeSnapshot>(
        value: ref.watch(homeStateProvider),
        loadingMessage: 'Loading your visions',
        onRetry: ref.read(homeViewModelProvider).refresh,
        builder: (home) => _content(context, ref, home.visions),
      ),
    ),
  );

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    List<VisionSummary> visions,
  ) => RefreshIndicator(
    onRefresh: ref.read(homeViewModelProvider).refresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.s20),
      children: _items(context, visions),
    ),
  );

  List<Widget> _items(BuildContext context, List<VisionSummary> visions) => [
    const SectionHeader(title: 'Your visions'),
    const SizedBox(height: AppSpacing.s16),
    if (visions.isEmpty) ...[
      const Text('Your next bottle starts with a wish.'),
      const SizedBox(height: AppSpacing.s16),
    ],
    PrimaryButton(
      label: 'Create vision',
      onPressed: () => context.go('/visions/new'),
    ),
    const SizedBox(height: AppSpacing.s24),
    for (final vision in visions)
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
        child: _card(context, vision),
      ),
  ];

  Widget _card(BuildContext context, VisionSummary vision) => LayoutBuilder(
    builder: (context, constraints) => AppCard(
      onTap: () => context.go('/visions/${Uri.encodeComponent(vision.id)}'),
      child: constraints.maxWidth < 360
          ? _stackedCard(vision)
          : _horizontalCard(vision),
    ),
  );

  Widget _stackedCard(VisionSummary vision) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(child: BottleArt(bottle: vision.bottle)),
      const SizedBox(height: AppSpacing.s12),
      _summary(vision),
    ],
  );

  Widget _horizontalCard(VisionSummary vision) => Row(
    children: [
      BottleArt(bottle: vision.bottle),
      const SizedBox(width: AppSpacing.s12),
      Expanded(child: _summary(vision)),
    ],
  );

  Widget _summary(VisionSummary vision) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(vision.title, style: AppTextStyles.cardTitle),
      const SizedBox(height: AppSpacing.s6),
      Text('${vision.bottle.balls} / ${vision.bottle.capacity} balls'),
      Text('Target: ${vision.targetDate}', style: AppTextStyles.bodyMuted),
      Text(vision.status, style: AppTextStyles.link),
    ],
  );
}
