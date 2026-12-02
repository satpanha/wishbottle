import '../../../core/network/api_client.dart';
import '../../auth/domain/user.dart';
import '../../today/domain/today_result.dart';
import '../../vision/domain/vision_summary.dart';

class HomeRemoteDataSource {
  const HomeRemoteDataSource(this.client);
  final ApiClient client;

  Future<User> me() async => User.fromJson(await client.get('/me'));
  Future<List<VisionSummary>> visions() => client.getList('/visions', VisionSummary.fromJson);
  Future<TodayResult> today() async => TodayResult.fromJson(await client.get('/today'));
}
