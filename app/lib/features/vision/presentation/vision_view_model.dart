import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';
import '../../../core/network/api_exception.dart';
import '../domain/achievement_sharing.dart';
import '../domain/constants.dart';

import '../../../core/utils/error_message.dart';
import '../domain/plan_entry.dart';
import '../domain/activity.dart';
import '../domain/completed_vision.dart';
import '../../complete/domain/constants.dart';
import '../domain/vision_repository.dart';
import 'vision_state.dart';

class VisionViewModel extends Notifier<VisionState> {
  VisionViewModel(
    this.repository,
    this.id,
    this.onChanged,
    this.onDeleted,
    this.sharing,
    this.onReflected,
  );
  final VisionRepository repository;
  final AchievementSharing sharing;
  final String id;
  final void Function() onChanged, onDeleted, onReflected;
  Future<void> _operations = Future.value();

  @override
  VisionState build() {
    Future.microtask(load);
    return const VisionState(isLoading: true);
  }

  Future<void> load() async {
    if (state.completion == null) await _run(() async {});
  }

  Future<void> replan() async {
    if (state.isBusy || !state.needsReplan) return;
    state = state.copyWith(isReplanning: true);
    try {
      await repository.replan(id);
      if (!ref.mounted) return;
      final vision = await repository.load(id);
      if (ref.mounted) {
        state = VisionState(vision: vision);
        onChanged();
      }
    } catch (error) {
      if (ref.mounted) state = state.copyWith(error: _replanError(error));
    } finally {
      if (ref.mounted) state = state.copyWith(isReplanning: false, error: state.error);
    }
  }

  String _replanError(Object error) => switch (error) {
    ApiException(statusCode: 409) => replanConflictMessage,
    ApiException(statusCode: 429) => replanLimitMessage,
    _ => replanErrorMessage,
  };

  Future<void> shareAchievement(Future<Uint8List> Function() capture) async {
    if (!state.canShare || state.isLoading || state.isReplanning || state.isSharing) return;
    state = state.copyWith(isSharing: true);
    try {
      final result = await repository.share(id);
      if (!ref.mounted) return;
      final png = sharing.supportsImages ? await capture() : null;
      if (!ref.mounted) return;
      final outcome = await sharing.share(result.text, png);
      if (ref.mounted) {
        state = state.copyWith(shareMessage: _shareMessage(outcome));
      }
    } catch (_) {
      if (ref.mounted) state = state.copyWith(shareMessage: shareErrorMessage);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false, shareMessage: state.shareMessage);
      }
    }
  }

  String? _shareMessage(ShareOutcome outcome) => switch (outcome) {
    ShareOutcome.shared => null,
    ShareOutcome.textShared => textSharedMessage,
    ShareOutcome.textCopied => textCopiedMessage,
  };

  Future<void> complete(Activity activity) async {
    if (state.isBusy || state.vision == null || activity.completedAt != null) return;
    await _run(() async {
      final result = await repository.complete(activity.id);
      if (!ref.mounted) return;
      state = state.copyWith(vision: completedVision(state.vision!, result), completion: result);
      onChanged();
    }, reload: false);
  }

  Future<bool> saveReflection(String text) async {
    final result = state.completion;
    if (result == null || state.isSavingReflection) return false;
    final trimmed = text.trim();
    if (!_validReflection(trimmed)) return false;
    state = state.copyWith(isSavingReflection: true);
    try {
      await repository.reflect(result.activity.id, trimmed);
      if (!ref.mounted) return false;
      state = state.copyWith(isSavingReflection: false);
      onChanged();
      onReflected();
      return true;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSavingReflection: false, reflectionError: errorMessage(error));
      }
      return false;
    }
  }

  bool _validReflection(String text) {
    if (text.isNotEmpty && text.length <= maximumReflectionLength) return true;
    state = state.copyWith(
      reflectionError: 'Write 1–$maximumReflectionLength characters, or skip.',
    );
    return false;
  }

  void dismissCompletion() {
    if (state.isSavingReflection || state.completion == null) return;
    state = state.copyWith(clearCompletion: true);
    unawaited(load());
  }

  Future<PlanSaveResult> update(PlanEntry entry) => _mutate(() => repository.update(entry));

  Future<void> delete(PlanEntry entry) async {
    await _mutate(() async {
      await repository.delete(entry);
      if (entry.kind == PlanKind.visions && ref.mounted) onDeleted();
    }, reload: entry.kind != PlanKind.visions);
  }

  Future<PlanSaveResult> _mutate(Future<void> Function() action, {bool reload = true}) async {
    if (state.isBusy) {
      return const PlanSaveResult(error: 'Please wait for the plan to finish loading.');
    }
    return _run(() async {
      await action();
      if (ref.mounted) onChanged();
    }, reload: reload);
  }

  Future<PlanSaveResult> _run(Future<void> Function() action, {bool reload = true}) {
    if (ref.mounted) state = state.copyWith(isLoading: true);
    final result = _operations.then((_) => _perform(action, reload));
    _operations = result.then((_) {});
    return result;
  }

  Future<PlanSaveResult> _perform(Future<void> Function() action, bool reload) async {
    if (!ref.mounted) return const PlanSaveResult(error: 'The plan was closed.');
    state = state.copyWith(isLoading: true);
    try {
      await action();
      if (reload && ref.mounted) {
        final vision = await repository.load(id);
        if (ref.mounted) state = VisionState(vision: vision);
      }
      return const PlanSaveResult();
    } catch (error) {
      return _failure(error);
    } finally {
      _finish();
    }
  }

  PlanSaveResult _failure(Object error) {
    final result = PlanSaveResult(error: errorMessage(error), dateError: targetDateError(error));
    if (ref.mounted) state = state.copyWith(error: result.error, dateError: result.dateError);
    return result;
  }

  void _finish() {
    if (ref.mounted) {
      state = state.copyWith(isLoading: false, error: state.error, dateError: state.dateError);
    }
  }
}
