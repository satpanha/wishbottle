import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../di/providers.dart';
import '../../features/auth/presentation/auth_state.dart';
import '../../features/vision/domain/activity.dart';
import '../../features/vision/presentation/vision_state.dart';
import '../../features/vision/presentation/views/vision_detail_view.dart';

class VisionDetailRoute extends ConsumerStatefulWidget {
  const VisionDetailRoute({super.key, required this.visionId, this.completeOnOpen});
  final String visionId;
  final Activity? completeOnOpen;

  @override
  ConsumerState<VisionDetailRoute> createState() => _VisionDetailRouteState();
}

class _VisionDetailRouteState extends ConsumerState<VisionDetailRoute> {
  bool _started = false, _scheduled = false;
  String get _id => widget.visionId;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(authStateProvider.select((state) => state.status));
    if (status != AuthStatus.signedIn) return const SizedBox.expand();
    final state = ref.watch(visionStateProvider(_id));
    ref.listen(visionStateProvider(_id), (before, after) {
      if (widget.completeOnOpen != null && before?.completion != null && after.completion == null) {
        _returnHome();
      }
    });
    _startWhenReady(state);
    return Stack(
      children: [
        VisionDetailView(visionId: _id),
        _editAction(state.isBusy),
      ],
    );
  }

  Widget _editAction(bool busy) => PositionedDirectional(
    top: MediaQuery.paddingOf(context).top,
    end: 8,
    child: SizedBox(
      height: kToolbarHeight,
      child: Center(
        child: TextButton(
          onPressed: busy ? null : () => context.go('/visions/${Uri.encodeComponent(_id)}/review'),
          child: const Text('Edit plan'),
        ),
      ),
    ),
  );

  void _startWhenReady(VisionState state) {
    final activity = widget.completeOnOpen;
    if (activity == null || _started || _scheduled || state.isLoading || state.vision == null) {
      return;
    }
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scheduled = false;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      _started = true;
      ref.read(visionViewModelProvider(_id)).complete(activity);
    });
  }

  void _returnHome() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) context.pop();
  });
}
