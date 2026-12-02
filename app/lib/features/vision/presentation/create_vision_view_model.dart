import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_message.dart';
import '../domain/vision.dart';
import '../domain/vision_draft.dart';
import '../domain/vision_repository.dart';
import 'vision_state.dart';

class CreateVisionViewModel extends Notifier<VisionState> {
  CreateVisionViewModel(this.repository, this.onCreated);
  final VisionRepository repository;
  final void Function(Vision) onCreated;

  @override
  VisionState build() => const VisionState();

  Future<void> create(VisionDraft draft) async {
    if (state.isLoading) return;
    state = const VisionState(isLoading: true);
    try {
      final vision = await repository.create(
        VisionDraft(
          title: draft.title.trim(),
          description: draft.description,
          targetDate: draft.targetDate.trim(),
        ),
      );
      if (!ref.mounted) return;
      state = VisionState(vision: vision);
      onCreated(vision);
    } catch (error) {
      if (ref.mounted) {
        state = VisionState(error: errorMessage(error), dateError: targetDateError(error));
      }
    }
  }
}
