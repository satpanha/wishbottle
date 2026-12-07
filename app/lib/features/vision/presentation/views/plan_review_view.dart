import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/vision.dart';
import '../../domain/plan_entry.dart';
import '../vision_state.dart';
import '../widgets/plan_entry_actions.dart';
import '../widgets/plan_tree.dart';
import 'vision_detail_view.dart';

class PlanReviewView extends ConsumerStatefulWidget {
  const PlanReviewView({super.key, required this.visionId});
  final String visionId;

  @override
  ConsumerState<PlanReviewView> createState() => _PlanReviewViewState();
}

class _PlanReviewViewState extends ConsumerState<PlanReviewView> {
  bool _leaving = false;
  String get visionId => widget.visionId;

  void _accept() {
    if (_leaving) return;
    setState(() => _leaving = true);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(visionStateProvider(visionId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan review'),
        leading: IconButton(
          tooltip: 'Back to home',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: _body(state),
    );
  }

  Widget _body(VisionState state) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(AppSpacing.s20),
      children: [
        if (state.isLoading) const LinearProgressIndicator(semanticsLabel: 'Loading plan'),
        if (state.error != null) _error(ref, state.error!),
        if (state.vision != null) ..._plan(context, state),
      ],
    ),
  );

  Widget _error(WidgetRef ref, String error) => Column(
    children: [
      Text(error),
      TextButton(
        onPressed: ref.read(visionViewModelProvider(visionId)).load,
        child: const Text('Reload plan'),
      ),
    ],
  );

  List<Widget> _plan(BuildContext context, VisionState state) {
    final vision = state.vision!;
    return [
      ..._heading(vision),
      _feasibility(vision),
      const SizedBox(height: AppSpacing.s12),
      Text('${vision.bottle.balls} / ${vision.bottle.capacity} balls', style: AppTextStyles.link),
      _detailButton(context, state.isBusy),
      PlanTree(missions: vision.missions, visionId: visionId),
      const SizedBox(height: 24),
      PrimaryButton(label: 'Looks good', onPressed: state.isLoading || _leaving ? null : _accept),
    ];
  }

  List<Widget> _heading(Vision vision) => [
    Semantics(header: true, child: Text(vision.title, style: AppTextStyles.profileName)),
    Text(vision.description, style: AppTextStyles.body),
    Text('Target: ${vision.targetDate}', style: AppTextStyles.meta),
    Align(
      alignment: Alignment.centerRight,
      child: PlanEntryActions(entry: PlanEntry.vision(vision), visionId: visionId),
    ),
    const SizedBox(height: AppSpacing.s12),
  ];

  Widget _detailButton(BuildContext context, bool busy) => TextButton.icon(
    onPressed: busy
        ? null
        : () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => VisionDetailView(visionId: visionId))),
    icon: const Icon(Icons.auto_awesome_outlined),
    label: const Text('View bottle'),
  );

  Widget _feasibility(Vision vision) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Feasibility: ${vision.feasibility.score}/100', style: AppTextStyles.cardTitle),
        Text(vision.feasibility.note),
        if (vision.feasibility.suggestedTargetDate != null)
          Text('Suggested target: ${vision.feasibility.suggestedTargetDate}'),
      ],
    ),
  );
}
