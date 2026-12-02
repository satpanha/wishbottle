import 'package:dio/dio.dart';
import 'package:wish_bottle/core/utils/json.dart';

import 'fixtures.dart';
import 'stub_adapter.dart';

class CompletionApi {
  bool completed = false;
  int? completionFailure, reflectionFailure;
  final List<RequestOptions> requests = [];

  ResponseBody respond(RequestOptions request) {
    requests.add(request);
    final failure = request.path.endsWith('/complete') ? completionFailure : reflectionFailure;
    if (request.path.startsWith('/activities/') && failure != null) {
      return jsonResponse({
        'error': {'code': 'ERROR', 'message': 'Please try again.'},
      }, status: failure);
    }
    if (request.path.endsWith('/complete')) {
      completed = true;
      return jsonResponse(completionJson);
    }
    return jsonResponse(switch (request.path) {
      '/me' => completed ? {...userJson, 'xp': 130, 'currentStreak': 1} : userJson,
      '/today' => completed ? {...todayJson, 'completedToday': 1, 'items': <Object>[]} : todayJson,
      '/visions' => [vision],
      '/activities/activity-1/reflection' => {'id': 'reflection-1'},
      _ => vision,
    }, status: request.path.endsWith('/reflection') ? 201 : 200);
  }

  Json get vision => completed
      ? {
          ...visionJson,
          'status': 'completed',
          'bottle': {'color': '#7772b5', 'balls': 1, 'capacity': 1, 'isFull': true},
          'missions': [
            {
              ...missionJson,
              'tasks': [
                {
                  ...taskJson,
                  'completedAt': '2026-12-01T00:00:00.000Z',
                  'activities': [completionJson['activity']],
                },
              ],
            },
          ],
        }
      : visionJson;
}
