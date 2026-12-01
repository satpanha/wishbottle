import '../../../core/utils/json.dart';
import 'bottle.dart';
import 'feasibility.dart';

class VisionSummary {
  const VisionSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.targetDate,
    required this.status,
    required this.feasibility,
    required this.bottle,
    required this.overdueTaskCount,
    required this.createdAt,
  });
  final String id, title, description, targetDate, status, createdAt;
  final Feasibility feasibility;
  final Bottle bottle;
  final int overdueTaskCount;

  factory VisionSummary.fromJson(Json json) => VisionSummary(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    targetDate: json['targetDate'] as String,
    status: json['status'] as String,
    feasibility: Feasibility.fromJson(json['feasibility'] as Json),
    bottle: Bottle.fromJson(json['bottle'] as Json),
    overdueTaskCount: json['overdueTaskCount'] as int,
    createdAt: json['createdAt'] as String,
  );
}
