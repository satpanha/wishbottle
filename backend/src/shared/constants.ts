export const LIMITS = {
  title: 200, description: 2000, reflection: 1000, bodyBytes: 100 * 1024,
  minPassword: 8, minSecret: 32, minMinutes: 5, maxMinutes: 30, minBcryptCost: 4, maxPort: 65535,
  minMissions: 2, maxMissions: 4, minTasks: 3, maxTasks: 7,
  minActivities: 2, maxActivities: 4, maxPlanActivities: 60,
} as const;

export const DEFAULTS = {
  port: 3000, databaseFile: './wishbottle.db', bcryptCost: 12,
  tokenExpiry: '7d', bottleColor: '#8B7CC8', estimatedMinutes: 10,
  xpForNextLevel: 100, globalRequests: 100, authRequests: 10,
  rateWindowMs: 60_000, mockTaskCount: 6, mockTasksPerMission: 3,
  mockSecondMinutes: 15, mockScore: 85, mockSuggestedScore: 60,
  millisecondsPerDay: 86_400_000,
} as const;

export const XP = { activity: 10, task: 20, bottle: 100 } as const;

export const ENCOURAGEMENTS = [
  'You showed up. That counts.', 'One small step is still a step.', 'You did something real today.',
  'Proud of you for starting.', 'Progress, not perfection.',
] as const;

export const REFLECTION_PROMPTS = [
  'What did you just prove to yourself?', 'How do you feel right now, compared to before you started?',
  'What made this step possible today?', 'What is one kind thing you can say to yourself?',
  'What would you tell a friend who just did this?',
] as const;

export const BADGES = {
  first_ball: 'First Ball', streak_3: '3-Day Streak', streak_7: '7-Day Streak',
  bottle_full: 'Bottle Full', level_5: 'Level 5', reflector: 'Reflector',
} as const;

export const BADGE_THRESHOLDS = { streak3: 3, streak7: 7, level: 5, reflections: 5 } as const;
export const PLANNING = {
  requests: 10, windowMs: 3_600_000, timeoutMs: 60_000, maxTokens: 8192, attempts: 2,
  minimumDays: 3, extendedDays: 7, completedTitles: 30, userPromptCharacters: 4_000,
} as const;
