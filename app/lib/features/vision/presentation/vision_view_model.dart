import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_message.dart';
import '../domain/plan_entry.dart';
import '../domain/vision_repository.dart';
import 'vision_state.dart';

class VisionViewModel extends Notifier<VisionState> {
  VisionViewModel(this.repository, this.id, this.onChanged, this.onDeleted);
  final VisionRepository repository;
  final String id;
  final void Function() onChanged, onDeleted;

  @override
  VisionState build() {
    Future.microtask(load);
    return const VisionState(isLoading: true);
  }

  Future<void> load() => _run(() async {});

  Future<void> update(PlanEntry entry) => _mutate(() => repository.update(entry));

  Future<void> delete(PlanEntry entry) => _mutate(() async {
    await repository.delete(entry);
    if (entry.kind == PlanKind.visions && ref.mounted) onDeleted();
  }, reload: entry.kind != PlanKind.visions);

  Future<void> _mutate(Future<void> Function() action, {bool reload = true}) async {
    if (state.isLoading) return;
    await _run(() async {
      await action();
      onChanged();
    }, reload: reload);
  }

  Future<void> _run(Future<void> Function() action, {bool reload = true}) async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoading: true);
    try {
      await action();
      if (!reload || !ref.mounted) return;
      final vision = await repository.load(id);
      if (ref.mounted) state = VisionState(vision: vision);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isLoading: false, error: errorMessage(error));
      }
    }
  }
}
