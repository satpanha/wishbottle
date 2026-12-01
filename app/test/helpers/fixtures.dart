import 'package:wish_bottle/features/auth/domain/user.dart';

const badgeJson = {
  'code': 'first_ball',
  'title': 'First Ball',
  'earnedAt': '2026-12-01T00:00:00.000Z',
};
const userJson = {
  'id': 'user-1',
  'email': 'kind@example.com',
  'name': 'Kind',
  'timezone': 'Asia/Phnom_Penh',
  'xp': 110,
  'level': 2,
  'xpIntoLevel': 10,
  'xpForNextLevel': 100,
  'currentStreak': 3,
  'longestStreak': 7,
  'lastActiveDate': '2026-12-01',
  'badges': [badgeJson],
};
final testUser = User.fromJson(userJson);
const activityJson = {
  'id': 'activity-1',
  'taskId': 'task-1',
  'title': 'Read',
  'estimatedMinutes': 10,
  'position': 0,
  'completedAt': null,
};
const taskJson = {
  'id': 'task-1',
  'missionId': 'mission-1',
  'title': 'Start',
  'description': 'A small step',
  'position': 0,
  'dueDate': '2026-12-01',
  'completedAt': null,
  'activities': [activityJson],
};
const missionJson = {
  'id': 'mission-1',
  'visionId': 'vision-1',
  'title': 'Week 1',
  'description': 'Begin gently',
  'position': 0,
  'startDate': '2026-12-01',
  'endDate': '2026-12-07',
  'tasks': [taskJson],
};
const visionJson = {
  'id': 'vision-1',
  'title': 'Learn',
  'description': '',
  'targetDate': '2026-12-31',
  'status': 'active',
  'feasibility': {'score': 80, 'note': 'A small step helps.', 'suggestedTargetDate': null},
  'bottle': {'color': '#7772b5', 'capacity': 1, 'balls': 0, 'isFull': false},
  'overdueTaskCount': 1,
  'createdAt': '2026-12-01T00:00:00.000Z',
  'missions': [missionJson],
};
final completionJson = {
  'activity': {...activityJson, 'completedAt': '2026-12-01T00:00:00.000Z'},
  'xpGained': 130,
  'user': {'xp': 130, 'level': 2, 'leveledUp': true, 'currentStreak': 1, 'longestStreak': 1},
  'bottle': {'visionId': 'vision-1', 'balls': 1, 'capacity': 1, 'isFull': true, 'justFilled': true},
  'taskCompleted': true,
  'newBadges': [
    {'code': 'first_ball', 'title': 'First Ball'},
  ],
  'encouragement': 'You showed up. That counts.',
  'reflectionPrompt': 'What did you just prove to yourself?',
};
const todayJson = {
  'date': '2026-12-01',
  'completedToday': 0,
  'totalToday': 1,
  'items': [
    {
      'activity': activityJson,
      'task': {'id': 'task-1', 'title': 'Start'},
      'vision': {'id': 'vision-1', 'title': 'Learn', 'bottleColor': '#7772b5'},
    },
  ],
};
