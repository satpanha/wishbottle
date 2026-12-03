import 'package:dio/dio.dart';
import 'package:wish_bottle/core/utils/json.dart';

import 'completion_api.dart';
import 'fixtures.dart';
import 'stub_adapter.dart';

class ProfileApi extends CompletionApi {
  Json me = {...userJson};
  final completion = {
    ...completionJson,
    'user': {'xp': 235, 'level': 3, 'leveledUp': true, 'currentStreak': 4, 'longestStreak': 7},
    'newBadges': [
      {'code': 'future_badge', 'title': 'A Future Badge'},
    ],
  };

  @override
  ResponseBody respond(RequestOptions request) {
    final response = super.respond(request);
    if (request.path == '/me') return jsonResponse(me);
    if (request.path.endsWith('/complete')) {
      me = {...me, 'xp': 235, 'level': 3, 'xpIntoLevel': 35, 'currentStreak': 4};
      return jsonResponse(completion);
    }
    return response;
  }
}
