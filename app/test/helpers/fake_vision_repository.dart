import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_draft.dart';
import 'package:wish_bottle/features/vision/domain/vision_repository.dart';
import 'package:wish_bottle/features/vision/domain/share_result.dart';

import 'fixtures.dart';
import 'package:wish_bottle/features/complete/domain/complete_result.dart';
import 'package:wish_bottle/features/complete/domain/reflection_result.dart';
import 'package:wish_bottle/features/vision/domain/completed_vision.dart';

class FakeVisionRepository implements VisionRepository {
  Vision current = Vision.fromJson(visionJson);
  VisionDraft? draft;
  Object? failure;
  Future<Vision> Function()? creating;
  Future<Vision> Function()? loading;
  Future<void> Function()? saving;
  final List<String> loaded = [];
  final List<PlanEntry> updated = [], deleted = [];
  Future<CompleteResult> Function()? completing;
  Future<ReflectionResult> Function()? reflecting;
  final List<String> completed = [];
  final List<(String, String)> reflections = [];
  final List<String> replans = [], shares = [];
  Future<Vision> Function()? replanning;

  @override
  Future<Vision> replan(String id) async {
    replans.add(id);
    if (failure != null) throw failure!;
    return replanning == null ? current : replanning!();
  }

  @override
  Future<ShareResult> share(String id) async {
    shares.add(id);
    if (failure != null) throw failure!;
    return const ShareResult(
      text: 'Server achievement',
      balls: 1,
      capacity: 1,
      level: 2,
      currentStreak: 1,
    );
  }

  @override
  Future<CompleteResult> complete(String activityId) async {
    completed.add(activityId);
    if (failure != null) throw failure!;
    final result = completing == null
        ? CompleteResult.fromJson(completionJson)
        : await completing!();
    current = completedVision(current, result);
    return result;
  }

  @override
  Future<ReflectionResult> reflect(String activityId, String text) async {
    reflections.add((activityId, text));
    if (failure != null) throw failure!;
    return reflecting == null
        ? const ReflectionResult(id: 'reflection-1')
        : await reflecting!();
  }

  @override
  Future<Vision> create(VisionDraft draft) async {
    this.draft = draft;
    if (failure != null) throw failure!;
    return creating == null ? current : creating!();
  }

  @override
  Future<Vision> load(String id) async {
    loaded.add(id);
    if (failure != null) throw failure!;
    return loading == null ? current : loading!();
  }

  @override
  Future<void> update(PlanEntry entry) async {
    updated.add(entry);
    if (failure != null) throw failure!;
    if (saving != null) await saving!();
  }

  @override
  Future<void> delete(PlanEntry entry) async {
    deleted.add(entry);
    if (failure != null) throw failure!;
  }
}
