import '../../../core/utils/json.dart';

class Badge {
  const Badge({required this.code, required this.title, required this.earnedAt});
  final String code;
  final String title;
  final String earnedAt;

  factory Badge.fromJson(Json json) => Badge(
    code: json['code'] as String,
    title: json['title'] as String,
    earnedAt: json['earnedAt'] as String,
  );
}
