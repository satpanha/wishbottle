import '../../../core/utils/json.dart';

class Bottle {
  const Bottle({
    required this.color,
    required this.capacity,
    required this.balls,
    required this.isFull,
  });
  final String color;
  final int capacity, balls;
  final bool isFull;

  factory Bottle.fromJson(Json json) => Bottle(
    color: json['color'] as String,
    capacity: json['capacity'] as int,
    balls: json['balls'] as int,
    isFull: json['isFull'] as bool,
  );
}
