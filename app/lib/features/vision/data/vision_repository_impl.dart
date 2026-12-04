import '../domain/plan_entry.dart';
import '../../complete/domain/complete_result.dart';
import '../../complete/domain/reflection_result.dart';
import '../domain/vision.dart';
import '../domain/vision_draft.dart';
import '../domain/vision_repository.dart';
import 'vision_remote_data_source.dart';
import '../domain/share_result.dart';

class VisionRepositoryImpl implements VisionRepository {
  const VisionRepositoryImpl(this.remote);
  final VisionRemoteDataSource remote;

  @override
  Future<Vision> create(VisionDraft draft) => remote.create(draft);
  @override
  Future<Vision> load(String id) => remote.load(id);
  @override
  Future<Vision> replan(String id) => remote.replan(id);
  @override
  Future<ShareResult> share(String id) => remote.share(id);
  @override
  Future<void> update(PlanEntry entry) => remote.update(entry);
  @override
  Future<void> delete(PlanEntry entry) => remote.delete(entry);

  @override
  Future<CompleteResult> complete(String activityId) => remote.complete(activityId);
  @override
  Future<ReflectionResult> reflect(String activityId, String text) =>
      remote.reflect(activityId, text);
}
