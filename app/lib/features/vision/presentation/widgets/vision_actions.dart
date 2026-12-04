import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/di/providers.dart';
import '../../domain/constants.dart';

class ReplanBanner extends ConsumerWidget {
  const ReplanBanner({super.key, required this.visionId});
  final String visionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(visionStateProvider(visionId));
    if (!state.needsReplan) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(replanMessage),
            if (state.isReplanning)
              const LinearProgressIndicator(semanticsLabel: 'Re-planning'),
            TextButton(
              onPressed: state.isBusy
                  ? null
                  : ref.read(visionViewModelProvider(visionId)).replan,
              child: const Text('Re-plan with AI'),
            ),
          ],
        ),
      ),
    );
  }
}

class ShareAchievementButton extends ConsumerWidget {
  const ShareAchievementButton({super.key, required this.visionId, required this.capture});
  final String visionId;
  final Future<Uint8List> Function() capture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(visionStateProvider(visionId));
    if (!state.canShare) return const SizedBox.shrink();
    return TextButton.icon(
      onPressed: state.isLoading || state.isSharing || state.isReplanning
          ? null
          : () => ref.read(visionViewModelProvider(visionId)).shareAchievement(capture),
      icon: const Icon(Icons.share_outlined),
      label: Text(state.isSharing ? 'Preparing achievement…' : 'Share achievement'),
    );
  }
}
