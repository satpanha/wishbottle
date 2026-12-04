import { expect, test } from 'vitest';
import { ENCOURAGEMENTS, REFLECTION_PROMPTS } from '../src/shared/constants.js';
import { completeResult, singleActivityVision } from './helpers/completion.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture({ pick: (messages) => messages[0] });

test('completion returns the exact DTO and persists ten XP, a ball, and the first streak', async () => {
  const vision = await fixture.create();
  const { activity } = firstStep(vision);
  const result = await completeResult(fixture, activity.id);
  expect(result).toEqual({ activity: { ...activity, completedAt: now }, xpGained: 10,
    user: { xp: 10, level: 1, leveledUp: false, currentStreak: 1, longestStreak: 1 },
    bottle: { visionId: vision.id, capacity: 12, balls: 1, isFull: false, justFilled: false },
    taskCompleted: false, newBadges: [{ code: 'first_ball', title: 'First Ball' }], encouragement: ENCOURAGEMENTS[0], reflectionPrompt: REFLECTION_PROMPTS[0] });
  const profile = await fixture.server.inject({ method: 'GET', url: '/me', headers: fixture.owner.headers });
  expect(profile.json()).toMatchObject({ xp: 10, level: 1, xpIntoLevel: 10, xpForNextLevel: 100,
    currentStreak: 1, longestStreak: 1, lastActiveDate: '2026-11-20', badges: [{ code: 'first_ball', title: 'First Ball', earnedAt: now }] });
  expect((await fixture.fetch(vision.id)).json().bottle.balls).toBe(1);
});

test('completion grants a task bonus only on its final activity and stamps the task', async () => {
  const vision = await fixture.create();
  const { task } = firstStep(vision);
  await completeResult(fixture, task.activities[0].id);
  const result = await completeResult(fixture, task.activities[1].id);
  expect(result).toMatchObject({ xpGained: 30, taskCompleted: true,
    user: { xp: 40, currentStreak: 1, longestStreak: 1 }, bottle: { balls: 2, justFilled: false } });
  expect(fixture.db.prepare('SELECT completed_at FROM tasks WHERE id = ?').get(task.id)).toEqual({ completed_at: now });
});

test('completion grants all bonuses, levels up, and persists the first full bottle', async () => {
  const { vision, task, activity } = await singleActivityVision(fixture);
  const result = await completeResult(fixture, activity.id);
  expect(result).toMatchObject({ xpGained: 130, taskCompleted: true,
    user: { xp: 130, level: 2, leveledUp: true }, bottle: { capacity: 1, balls: 1, isFull: true, justFilled: true } });
  expect(fixture.db.prepare('SELECT status, completed_at FROM visions WHERE id = ?').get(vision.id))
    .toEqual({ status: 'completed', completed_at: now });
  expect(fixture.db.prepare('SELECT completed_at FROM tasks WHERE id = ?').get(task.id)).toEqual({ completed_at: now });
  expect((await fixture.fetch(vision.id)).json()).toMatchObject({ status: 'completed', bottle: { isFull: true, balls: 1 } });
});

test('completion levels up when a regular ten-XP activity reaches exactly one hundred', async () => {
  const vision = await fixture.create();
  fixture.db.prepare('UPDATE users SET xp = 90 WHERE id = ?').run(fixture.owner.id);
  const result = await completeResult(fixture, firstStep(vision).activity.id);
  expect(result.user).toMatchObject({ xp: 100, level: 2, leveledUp: true });
  const response = await fixture.server.inject({ method: 'GET', url: '/me', headers: fixture.owner.headers });
  expect(response.json()).toMatchObject({ xp: 100, level: 2, xpIntoLevel: 0 });
});

test('completion runs the entire twelve-activity core loop with exactly six task bonuses', async () => {
  const vision = await fixture.create();
  const activities = vision.missions.flatMap((mission) => mission.tasks.flatMap((task) => task.activities));
  const results = [];
  for (const activity of activities) results.push(await completeResult(fixture, activity.id));
  expect(results.reduce((total, result) => total + result.xpGained, 0)).toBe(340);
  expect(results.filter((result) => result.taskCompleted)).toHaveLength(6);
  expect(results.filter((result) => result.bottle.justFilled)).toHaveLength(1);
  expect(results.at(-1)?.user).toEqual({ xp: 340, level: 4, leveledUp: true, currentStreak: 1, longestStreak: 1 });
  expect((await fixture.fetch(vision.id)).json().status).toBe('completed');
  expect(fixture.db.prepare('SELECT code FROM badges ORDER BY code').all()).toEqual([{ code: 'bottle_full' }, { code: 'first_ball' }]);
});

test('completion cannot repeat the first-full bonus after an activity is added to a filled vision', async () => {
  const { vision, task, activity } = await singleActivityVision(fixture);
  await completeResult(fixture, activity.id);
  const response = await fixture.server.inject({ method: 'POST', url: `/tasks/${task.id}/activities`,
    headers: fixture.owner.headers, payload: { title: 'One more step' } });
  expect(response.statusCode).toBe(201);
  const result = await completeResult(fixture, response.json().id as string);
  expect(result).toMatchObject({ xpGained: 30, user: { xp: 160 }, bottle: { isFull: true, justFilled: false } });
  expect(fixture.db.prepare('SELECT completed_at FROM visions WHERE id = ?').get(vision.id)).toEqual({ completed_at: now });
});
