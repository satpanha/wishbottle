import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/constants.dart';
import '../../complete/domain/complete_result.dart';
import '../../complete/domain/reflection_result.dart';
import '../domain/plan_entry.dart';
import '../domain/vision.dart';
import '../domain/vision_draft.dart';
import '../domain/share_result.dart';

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

  Future<Vision> replan(String id) async => Vision.fromJson(
    await client.post(
      '/visions/${Uri.encodeComponent(id)}/replan',
      {},
      receiveTimeout: planRequestTimeout,
    ),
  );

  Future<ShareResult> share(String id) async =>
      ShareResult.fromJson(await client.get('/visions/${Uri.encodeComponent(id)}/share'));

  Future<void> update(PlanEntry entry) async {
    await client.patch(_path(entry), _body(entry));
  }

  Future<void> delete(PlanEntry entry) => client.delete(_path(entry));

  Future<CompleteResult> complete(String activityId) async => CompleteResult.fromJson(
    await client.post('/activities/${Uri.encodeComponent(activityId)}/complete', {}),
  );

  Future<ReflectionResult> reflect(String activityId, String text) async =>
      ReflectionResult.fromJson(
        await client.post('/activities/${Uri.encodeComponent(activityId)}/reflection', {
          'text': text,
        }),
      );

  String _path(PlanEntry entry) => '/${entry.kind.name}/${Uri.encodeComponent(entry.id)}';

  Json _body(PlanEntry entry) => {
    'title': entry.title,
    if (entry.description != null) 'description': entry.description,
    if (entry.date != null)
      (entry.kind == PlanKind.visions ? 'targetDate' : 'dueDate'): entry.date,
    if (entry.minutes != null) 'estimatedMinutes': entry.minutes,
  };
}
