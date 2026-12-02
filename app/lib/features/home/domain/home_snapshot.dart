import '../../auth/domain/user.dart';
import '../../today/domain/today_result.dart';
import '../../vision/domain/vision_summary.dart';

class HomeSnapshot {
  HomeSnapshot({required this.user, required List<VisionSummary> visions, required this.today})
    : visions = List.unmodifiable(visions);
  final User user;
  final List<VisionSummary> visions;
  final TodayResult today;

  HomeSnapshot copyWith({User? user, List<VisionSummary>? visions, TodayResult? today}) =>
      HomeSnapshot(
        user: user ?? this.user,
        visions: visions ?? this.visions,
        today: today ?? this.today,
      );
}
