import 'package:wish_bottle/features/home/domain/home_repository.dart';
import 'package:wish_bottle/features/home/domain/home_snapshot.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';
import 'package:wish_bottle/features/vision/domain/vision_summary.dart';

import 'fixtures.dart';

class FakeHomeRepository implements HomeRepository {
  HomeSnapshot current = HomeSnapshot(
    user: testUser,
    visions: [VisionSummary.fromJson(visionJson)],
    today: TodayResult.fromJson(todayJson),
  );
  Object? failure;
  int loads = 0;

  @override
  Future<HomeSnapshot> load() async {
    loads++;
    if (failure != null) throw failure!;
    return current;
  }
}
