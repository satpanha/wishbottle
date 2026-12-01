import { expect, test, vi } from 'vitest';
import { completeResult } from './helpers/completion.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('completion persists same-day, next-day, and gap streak changes in the user timezone', async () => {
  const vision = await fixture.create();
  const activities = vision.missions.flatMap((mission) => mission.tasks.flatMap((task) => task.activities));
  expect((await completeResult(fixture, activities[0].id)).user.currentStreak).toBe(1);
  expect((await completeResult(fixture, activities[1].id)).user.currentStreak).toBe(1);
  vi.setSystemTime(new Date('2026-11-20T18:00:00Z'));
  expect((await completeResult(fixture, activities[2].id)).user.currentStreak).toBe(2);
  vi.setSystemTime(new Date('2026-11-23T18:00:00Z'));
  expect((await completeResult(fixture, activities[3].id)).user).toMatchObject({ currentStreak: 1, longestStreak: 2 });
  expect(fixture.db.prepare('SELECT last_active_date FROM users WHERE id = ?').get(fixture.owner.id))
    .toEqual({ last_active_date: '2026-11-24' });
});

test('completion honors an explicit user timezone on the same UTC instant', async () => {
  const california = fixture.account('America/Los_Angeles');
  const vision = await fixture.create(california);
  vi.setSystemTime(new Date('2026-11-20T18:00:00Z'));
  const response = await fixture.server.inject({ method: 'POST',
    url: `/activities/${firstStep(vision).activity.id}/complete`, headers: california.headers });
  expect(response.statusCode).toBe(200);
  expect(fixture.db.prepare('SELECT last_active_date FROM users WHERE id = ?').get(california.id))
    .toEqual({ last_active_date: '2026-11-20' });
});
