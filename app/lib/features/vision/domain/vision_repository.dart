import 'plan_entry.dart';
import 'vision.dart';
import 'vision_draft.dart';

abstract interface class VisionRepository {
  Future<Vision> create(VisionDraft draft);
  Future<Vision> load(String id);
  Future<void> update(PlanEntry entry);
  Future<void> delete(PlanEntry entry);
}
