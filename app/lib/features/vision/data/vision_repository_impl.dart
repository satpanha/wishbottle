import '../domain/plan_entry.dart';
import '../domain/vision.dart';
import '../domain/vision_draft.dart';
import '../domain/vision_repository.dart';
import 'vision_remote_data_source.dart';

class VisionRepositoryImpl implements VisionRepository {
  const VisionRepositoryImpl(this.remote);
  final VisionRemoteDataSource remote;

  @override
  Future<Vision> create(VisionDraft draft) => remote.create(draft);
  @override
  Future<Vision> load(String id) => remote.load(id);
  @override
  Future<void> update(PlanEntry entry) => remote.update(entry);
  @override
  Future<void> delete(PlanEntry entry) => remote.delete(entry);
}
