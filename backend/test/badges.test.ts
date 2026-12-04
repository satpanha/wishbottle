import { expect, test, vi } from 'vitest';
import { completeResult, singleActivityVision } from './helpers/completion.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

async function badges() {
  const response = await fixture.server.inject({ method: 'GET', url: '/me', headers: fixture.owner.headers });
  return response.json<{ badges: Array<{ code: string; title: string; earnedAt: string; }>; }>().badges;
}

test('awards First Ball once and exposes its original earnedAt in the profile', async () => {
  const { task } = firstStep(await fixture.create());
  expect((await completeResult(fixture, task.activities[0].id)).newBadges).toEqual([{ code: 'first_ball', title: 'First Ball' }]);
  vi.setSystemTime(new Date('2026-11-21T12:00:00Z'));
  expect((await completeResult(fixture, task.activities[1].id)).newBadges).toEqual([]);
  expect(await badges()).toEqual([{ code: 'first_ball', title: 'First Ball', earnedAt: now }]);
});

test.each([[2, 'streak_3', '3-Day Streak'], [6, 'streak_7', '7-Day Streak']] as const)
  ('awards the streak badge after %i previous consecutive days', async (previous, code, title) => {
    const { task } = firstStep(await fixture.create());
    fixture.db.prepare(`UPDATE users SET current_streak = ?, longest_streak = ?, last_active_date = ? WHERE id = ?`)
      .run(previous, previous, '2026-11-19', fixture.owner.id);
    expect((await completeResult(fixture, task.activities[0].id)).newBadges).toContainEqual({ code, title });
    expect((await completeResult(fixture, task.activities[1].id)).newBadges).toEqual([]);
    expect(await badges()).toContainEqual({ code, title, earnedAt: now });
  });

test('awards Bottle Full once across multiple full bottles', async () => {
  const first = await singleActivityVision(fixture);
  expect((await completeResult(fixture, first.activity.id)).newBadges).toContainEqual({ code: 'bottle_full', title: 'Bottle Full' });
  const second = await singleActivityVision(fixture);
  expect((await completeResult(fixture, second.activity.id)).newBadges).toEqual([]);
  expect((await badges()).filter((badge) => badge.code === 'bottle_full')).toHaveLength(1);
});

test('awards Level 5 on crossing 400 XP without repeating it on later completions', async () => {
  const { task } = firstStep(await fixture.create());
  fixture.db.prepare('UPDATE users SET xp = 390, level = 4 WHERE id = ?').run(fixture.owner.id);
  expect((await completeResult(fixture, task.activities[0].id)).newBadges).toContainEqual({ code: 'level_5', title: 'Level 5' });
  expect((await completeResult(fixture, task.activities[1].id)).newBadges).toEqual([]);
  expect(await badges()).toContainEqual({ code: 'level_5', title: 'Level 5', earnedAt: now });
});

test('awards Reflector exactly when the fifth reflection is saved, once', async () => {
  const { activity } = firstStep(await fixture.create());
  for (let index = 0; index < 6; index++) {
    const response = await fixture.server.inject({ method: 'POST', url: `/activities/${activity.id}/reflection`,
      headers: fixture.owner.headers, payload: { text: 'I made a small step.' } });
    expect(response.statusCode).toBe(201);
    expect((await badges()).filter((badge) => badge.code === 'reflector')).toHaveLength(index < 4 ? 0 : 1);
  }
  expect(await badges()).toEqual([{ code: 'reflector', title: 'Reflector', earnedAt: now }]);
});
