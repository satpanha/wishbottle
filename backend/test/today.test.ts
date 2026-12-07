import { expect, test } from 'vitest';
import type { TodayResult } from '../src/modules/today/today.schemas.js';
import { completeResult } from './helpers/completion.js';
import { expectJson } from './helpers/http.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

function today() {
  return expectJson<TodayResult>(fixture.server, { method: 'GET', url: '/today', headers: fixture.owner.headers }, 200);
}

test('today returns the exact empty response for an authenticated user with no visions', async () => {
  expect(await today()).toEqual({ date: '2026-11-20', completedToday: 0, totalToday: 0, items: [] });
});

test('today returns overdue and due incomplete activities oldest first with exact item fields', async () => {
  const vision = await fixture.create();
  const [current, overdue] = vision.missions[0].tasks;
  fixture.db.prepare('UPDATE tasks SET due_date = ? WHERE id = ?').run('2026-11-19', overdue.id);
  const result = await today();
  expect(result).toEqual({ date: '2026-11-20', completedToday: 0, totalToday: 4,
    items: [...overdue.activities, ...current.activities].map((activity) => ({ activity,
      task: { id: activity.taskId, title: activity.taskId === overdue.id ? overdue.title : current.title },
      vision: { id: vision.id, title: vision.title, bottleColor: vision.bottle.color } })) });
});

test('today counts local-day completions plus remaining due items and excludes older completions', async () => {
  const vision = await fixture.create();
  const { task } = firstStep(vision);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?')
    .run('2026-11-19T12:00:00Z', task.activities[0].id);
  expect(await today()).toMatchObject({ completedToday: 0, totalToday: 1, items: [expect.any(Object)] });
  await completeResult(fixture, task.activities[1].id);
  expect(await today()).toEqual({ date: '2026-11-20', completedToday: 1, totalToday: 1, items: [] });
});

test('today includes completions done early on future tasks in the daily progress counts', async () => {
  const vision = await fixture.create();
  await completeResult(fixture, vision.missions[0].tasks[1].activities[0].id);
  expect(await today()).toMatchObject({ completedToday: 1, totalToday: 3 });
});

test('today isolates users and includes archived and completed progress without pending items', async () => {
  const active = await fixture.create();
  const archived = await fixture.create();
  const completed = await fixture.create();
  await fixture.create(fixture.other);
  fixture.db.prepare('UPDATE visions SET status = ? WHERE id = ?').run('archived', archived.id);
  fixture.db.prepare('UPDATE visions SET status = ? WHERE id = ?').run('completed', completed.id);
  for (const vision of [archived, completed]) {
    fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?').run(now, firstStep(vision).activity.id);
  }
  const result = await today();
  expect(result).toMatchObject({ completedToday: 2, totalToday: 4 });
  expect(result.items.map((item) => item.vision.id)).toEqual([active.id, active.id]);
});

test('today requires authentication and rejects unknown query fields', async () => {
  expect((await fixture.server.inject({ method: 'GET', url: '/today' })).statusCode).toBe(401);
  expect((await fixture.server.inject({ method: 'GET', url: '/today?userId=forged', headers: fixture.owner.headers })).statusCode)
    .toBe(400);
});
