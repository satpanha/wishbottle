import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/ball_drop_bottle.dart';
import '../../../complete/domain/complete_result.dart';
import '../../../complete/domain/constants.dart';
import '../../../complete/presentation/widgets/reflection_sheet.dart';
import '../../../complete/presentation/widgets/completion_celebration.dart';
import '../vision_state.dart';
import '../widgets/completable_plan.dart';
import '../widgets/bottle_capture.dart';
import '../widgets/vision_actions.dart';

class VisionDetailView extends ConsumerStatefulWidget {
  const VisionDetailView({super.key, required this.visionId});
  final String visionId;

  @override
  ConsumerState<VisionDetailView> createState() => _VisionDetailViewState();
}

class _VisionDetailViewState extends ConsumerState<VisionDetailView>
    with SingleTickerProviderStateMixin {
  late final _drop = AnimationController(vsync: this, duration: ballDropDuration, value: 1);
  final _scroll = ScrollController();
  final _capture = BottleCapture();
  String get _id => widget.visionId;

  @override
  void dispose() {
    _drop.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(visionStateProvider(_id));
    _listen();
    return PopScope(
      canPop: !state.isBusy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Vision detail')),
        body: SafeArea(child: _body(state)),
      ),
    );
  }

  void _listen() {
    ref.listen(visionStateProvider(_id), (before, after) {
      if (after.completion != null && before?.completion != after.completion) {
        _present(after.completion!, after.celebration);
      }
      if (after.shareMessage != null && before?.shareMessage != after.shareMessage) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(after.shareMessage!)));
      }
    });
  }

  Widget _body(VisionState state) => Column(
    children: [
      if (state.isLoading) const LinearProgressIndicator(semanticsLabel: 'Loading vision'),
      if (state.error != null) _error(state),
      Expanded(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(AppSpacing.s20),
          children: [
            if (state.vision != null)
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: _content(state)),
          ],
        ),
      ),
    ],
  );

  Widget _error(VisionState state) => Column(
    children: [
      Text(state.error!),
      TextButton(
        onPressed: state.isBusy ? null : ref.read(visionViewModelProvider(_id)).load,
        child: const Text('Reload vision'),
      ),
    ],
  );

  List<Widget> _content(VisionState state) {
    final vision = state.vision!;
    return [
      _bottle(state),
      _progress(state),
      const SizedBox(height: AppSpacing.s16),
      Semantics(header: true, child: Text(vision.title, style: AppTextStyles.profileName)),
      Text(vision.description, style: AppTextStyles.body),
      Text('Target: ${vision.targetDate}', style: AppTextStyles.meta),
      const SizedBox(height: AppSpacing.s16),
      ShareAchievementButton(visionId: _id, capture: _capture.png),
      ReplanBanner(visionId: _id),
      CompletablePlan(
        missions: vision.missions,
        isBusy: state.isBusy,
        onComplete: ref.read(visionViewModelProvider(_id)).complete,
      ),
    ];
  }

  Widget _progress(VisionState state) => Center(
    child: Text(
      '${state.vision!.bottle.balls} / ${state.vision!.bottle.capacity} balls',
      key: const ValueKey('detail-progress'),
      style: AppTextStyles.cardTitle,
    ),
  );

  Widget _bottle(VisionState state) => Center(
    child: RepaintBoundary(
      key: _capture.key,
      child: BallDropBottle(bottle: state.vision!.bottle, animation: _drop),
    ),
  );

  Future<void> _present(CompleteResult result, String? celebration) async {
    try {
      await _animateDrop();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('+${result.xpGained} XP')));
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => ReflectionSheet(visionId: _id),
      );
      if (mounted && celebration != null) await _celebrate(celebration, result);
    } on TickerCanceled {
      return;
    } finally {
      if (mounted) ref.read(visionViewModelProvider(_id)).dismissCompletion();
    }
  }

  Future<void> _animateDrop() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _drop.value = 1;
      return;
    }
    _drop.value = 0;
    if (_scroll.hasClients) {
      await _scroll.animateTo(0, duration: bottleRevealDuration, curve: Curves.easeOut);
    }
    if (mounted) await _drop.forward().orCancel;
  }

  Future<void> _celebrate(String message, CompleteResult result) => showDialog<void>(
    context: context,
    builder: (_) => CompletionCelebration(
      message: message,
      result: result,
      shareAction: ShareAchievementButton(visionId: _id, capture: _capture.png),
    ),
  );
}
