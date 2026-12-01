import '../../../core/utils/json.dart';

class Feasibility {
  const Feasibility({required this.score, required this.note, required this.suggestedTargetDate});
  final int score;
  final String note;
  final String? suggestedTargetDate;

  factory Feasibility.fromJson(Json json) => Feasibility(
    score: json['score'] as int,
    note: json['note'] as String,
    suggestedTargetDate: json['suggestedTargetDate'] as String?,
  );
}
