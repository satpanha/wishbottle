import 'plan_entry.dart';
import '../../complete/domain/complete_result.dart';
import '../../complete/domain/reflection_result.dart';
import 'vision.dart';
import 'vision_draft.dart';
import 'share_result.dart';

abstract interface class VisionRepository {
  Future<Vision> create(VisionDraft draft);
  Future<Vision> load(String id);
  Future<Vision> replan(String id);
  Future<ShareResult> share(String id);
  Future<void> update(PlanEntry entry);
  Future<void> delete(PlanEntry entry);
  Future<CompleteResult> complete(String activityId);
  Future<ReflectionResult> reflect(String activityId, String text);
}
