import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/constants.dart';
import '../domain/plan_entry.dart';
import '../domain/vision.dart';
import '../domain/vision_draft.dart';

class VisionRemoteDataSource {
  const VisionRemoteDataSource(this.client);
  final ApiClient client;

  Future<Vision> create(VisionDraft draft) async => Vision.fromJson(
    await client.post('/visions', {
      'title': draft.title,
      'description': draft.description,
      'targetDate': draft.targetDate,
    }, receiveTimeout: planRequestTimeout),
  );

  Future<Vision> load(String id) async =>
      Vision.fromJson(await client.get('/visions/${Uri.encodeComponent(id)}'));

  Future<void> update(PlanEntry entry) async {
    await client.patch(_path(entry), _body(entry));
  }

  Future<void> delete(PlanEntry entry) => client.delete(_path(entry));

  String _path(PlanEntry entry) => '/${entry.kind.name}/${Uri.encodeComponent(entry.id)}';

  Json _body(PlanEntry entry) => {
    'title': entry.title,
    if (entry.description != null) 'description': entry.description,
    if (entry.date != null) (entry.kind == PlanKind.visions ? 'targetDate' : 'dueDate'): entry.date,
    if (entry.minutes != null) 'estimatedMinutes': entry.minutes,
  };
}
