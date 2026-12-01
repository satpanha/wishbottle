import '../../../core/utils/json.dart';

class CompletionBottle {
  const CompletionBottle({
    required this.visionId,
    required this.balls,
    required this.capacity,
    required this.isFull,
    required this.justFilled,
  });
  final String visionId;
  final int balls, capacity;
  final bool isFull, justFilled;

  factory CompletionBottle.fromJson(Json json) => CompletionBottle(
    visionId: json['visionId'] as String,
    balls: json['balls'] as int,
    capacity: json['capacity'] as int,
    isFull: json['isFull'] as bool,
    justFilled: json['justFilled'] as bool,
  );
}
