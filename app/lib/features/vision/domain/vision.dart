import '../../../core/utils/json.dart';
import 'mission.dart';
import 'vision_summary.dart';

class Vision extends VisionSummary {
  Vision({required VisionSummary summary, required List<Mission> missions})
    : missions = List.unmodifiable(missions),
      super(
        id: summary.id,
        title: summary.title,
        description: summary.description,
        targetDate: summary.targetDate,
        status: summary.status,
        feasibility: summary.feasibility,
        bottle: summary.bottle,
        overdueTaskCount: summary.overdueTaskCount,
        createdAt: summary.createdAt,
      );
  final List<Mission> missions;

  factory Vision.fromJson(Json json) => Vision(
    summary: VisionSummary.fromJson(json),
    missions: parseList(json['missions'], Mission.fromJson),
  );
}
