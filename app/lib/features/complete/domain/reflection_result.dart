import '../../../core/utils/json.dart';

class ReflectionResult {
  const ReflectionResult({required this.id});
  final String id;
  factory ReflectionResult.fromJson(Json json) => ReflectionResult(id: json['id'] as String);
}
