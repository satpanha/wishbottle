import '../../../core/utils/json.dart';

class Feasibility {
  const Feasibility({required this.score, required this.note, required this.suggestedTargetDate});
  final num score;
  final String note;
  final String? suggestedTargetDate;

  factory Feasibility.fromJson(Json json) => Feasibility(
    score: json['score'] as num,
    note: json['note'] as String,
    suggestedTargetDate: json['suggestedTargetDate'] as String?,
  );
}
