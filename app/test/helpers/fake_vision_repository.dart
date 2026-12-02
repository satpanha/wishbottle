import 'package:wish_bottle/features/vision/domain/plan_entry.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_draft.dart';
import 'package:wish_bottle/features/vision/domain/vision_repository.dart';

import 'fixtures.dart';

class FakeVisionRepository implements VisionRepository {
  Vision current = Vision.fromJson(visionJson);
  VisionDraft? draft;
  Object? failure;
  Future<Vision> Function()? creating;
  Future<void> Function()? saving;
  final List<String> loaded = [];
  final List<PlanEntry> updated = [], deleted = [];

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
    return current;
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
