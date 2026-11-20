export const LIMITS = {
  title: 200, description: 2000, bodyBytes: 100 * 1024,
  minPassword: 8, minSecret: 32, minMinutes: 5, maxMinutes: 30, minBcryptCost: 4, maxPort: 65535,
  minMissions: 2, maxMissions: 4, minTasks: 3, maxTasks: 7,
  minActivities: 2, maxActivities: 4, maxPlanActivities: 60,
} as const;

export const DEFAULTS = {
  port: 3000, databaseFile: './wishbottle.db', bcryptCost: 12,
  tokenExpiry: '7d', bottleColor: '#8B7CC8', estimatedMinutes: 10,
  xpForNextLevel: 100, globalRequests: 100, authRequests: 10,
  rateWindow: '1 minute', mockTaskCount: 6, mockTasksPerMission: 3,
  mockSecondMinutes: 15, mockScore: 85, mockSuggestedScore: 60,
  millisecondsPerDay: 86_400_000,
} as const;
