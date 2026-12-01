import '../../../core/utils/json.dart';
import 'user.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});
  final String token;
  final User user;

  factory AuthSession.fromJson(Json json) =>
      AuthSession(token: json['token'] as String, user: User.fromJson(json['user'] as Json));
}
