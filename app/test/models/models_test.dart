import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/auth/domain/auth_session.dart';
import 'package:wish_bottle/features/auth/domain/user.dart';
import 'package:wish_bottle/features/complete/domain/complete_result.dart';
import 'package:wish_bottle/features/complete/domain/reflection_result.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';
import 'package:wish_bottle/features/vision/domain/share_result.dart';
import 'package:wish_bottle/features/vision/domain/vision.dart';
import 'package:wish_bottle/features/vision/domain/vision_summary.dart';

import '../helpers/fixtures.dart';

void main() {
  test('parses user, earned badge and nullable last active date', _user);
  test('parses nested vision and summary with immutable collections', _vision);
  test('parses completion fields and new badges', _completion);
  test('parses today, auth session, reflection and share responses', _responses);
}

void _user() {
  final user = User.fromJson(userJson);
  expect(user.id, 'user-1');
  expect(user.email, 'kind@example.com');
  expect(user.name, 'Kind');
  expect(user.timezone, 'Asia/Phnom_Penh');
  expect([user.xp, user.level, user.xpIntoLevel, user.xpForNextLevel], [110, 2, 10, 100]);
  expect([user.currentStreak, user.longestStreak], [3, 7]);
  expect(user.lastActiveDate, '2026-12-01');
  expect(user.badges.single.code, 'first_ball');
  expect(user.badges.single.title, 'First Ball');
  expect(user.badges.single.earnedAt, badgeJson['earnedAt']);
  expect(User.fromJson({...userJson, 'lastActiveDate': null}).lastActiveDate, isNull);
  expect(() => user.badges.clear(), throwsUnsupportedError);
}

void _vision() {
  final vision = Vision.fromJson(visionJson);
  final task = vision.missions.single.tasks.single;
  expect(vision.id, VisionSummary.fromJson(visionJson).id);
  expect(vision.feasibility.score, 80);
  expect(vision.feasibility.suggestedTargetDate, isNull);
  expect(vision.bottle.capacity, 1);
  expect(vision.bottle.balls, 0);
  expect(vision.overdueTaskCount, 1);
  expect(vision.missions.single.visionId, vision.id);
  expect(task.missionId, vision.missions.single.id);
  expect(task.activities.single.taskId, task.id);
  expect(task.activities.single.estimatedMinutes, 10);
  expect(task.activities.single.completedAt, isNull);
  expect(() => vision.missions.clear(), throwsUnsupportedError);
  expect(() => task.activities.clear(), throwsUnsupportedError);
}

void _completion() {
  final result = CompleteResult.fromJson(completionJson);
  expect(result.activity.completedAt, isNotNull);
  expect(result.xpGained, 130);
  expect(result.user.xp, 130);
  expect(result.user.level, 2);
  expect(result.user.leveledUp, isTrue);
  expect(result.user.currentStreak, 1);
  expect(result.user.longestStreak, 1);
  expect(result.bottle.visionId, 'vision-1');
  expect(result.bottle.balls, result.bottle.capacity);
  expect(result.bottle.justFilled && result.bottle.isFull, isTrue);
  expect(result.taskCompleted, isTrue);
  expect(result.newBadges.single.title, 'First Ball');
  expect(result.encouragement, completionJson['encouragement']);
  expect(result.reflectionPrompt, completionJson['reflectionPrompt']);
  expect(() => result.newBadges.clear(), throwsUnsupportedError);
}

void _responses() {
  final today = TodayResult.fromJson(todayJson);
  expect([today.date, today.completedToday, today.totalToday], ['2026-12-01', 0, 1]);
  expect(today.items.single.vision.bottleColor, '#7772b5');
  expect(today.items.single.task.title, 'Start');
  expect(today.items.single.activity.id, 'activity-1');
  expect(AuthSession.fromJson({'token': 'test-token', 'user': userJson}).user.id, 'user-1');
  expect(ReflectionResult.fromJson({'id': 'reflection-1'}).id, 'reflection-1');
  final share = ShareResult.fromJson({
    'text': 'A small step.',
    'balls': 1,
    'capacity': 1,
    'level': 2,
    'currentStreak': 1,
  });
  expect(
    [share.text, share.balls, share.capacity, share.level, share.currentStreak],
    ['A small step.', 1, 1, 2, 1],
  );
}
