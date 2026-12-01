import '../../../core/utils/json.dart';

class BadgeAward {
  const BadgeAward({required this.code, required this.title});
  final String code, title;

  factory BadgeAward.fromJson(Json json) =>
      BadgeAward(code: json['code'] as String, title: json['title'] as String);
}
