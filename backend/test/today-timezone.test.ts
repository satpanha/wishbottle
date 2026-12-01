import { expect, test, vi } from 'vitest';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('today uses local midnight for due activities and daily completion counts', async () => {
  const vision = await fixture.create();
  const { task } = firstStep(vision);
  fixture.db.prepare('UPDATE tasks SET due_date = ? WHERE id = ?')
    .run('2026-11-21', vision.missions[0].tasks[1].id);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?')
    .run('2026-11-20T17:00:00Z', task.activities[0].id);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?')
    .run('2026-11-20T16:59:59Z', task.activities[1].id);
  vi.setSystemTime(new Date('2026-11-20T18:00:00Z'));
  const response = await fixture.server.inject({ method: 'GET', url: '/today', headers: fixture.owner.headers });
  expect(response.statusCode).toBe(200);
  expect(response.json()).toMatchObject({ date: '2026-11-21', completedToday: 1, totalToday: 3 });
  expect(response.json().items).toHaveLength(2);
});

test('today respects DST calendar days and a user timezone different from the default', async () => {
  const account = fixture.account('America/New_York');
  const vision = await fixture.create(account);
  const { task } = firstStep(vision);
  fixture.db.prepare('UPDATE tasks SET due_date = ? WHERE id = ?').run('2026-11-01', task.id);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?')
    .run('2026-11-01T04:00:00Z', task.activities[0].id);
  vi.setSystemTime(new Date('2026-11-02T04:30:00Z'));
  const response = await fixture.server.inject({ method: 'GET', url: '/today', headers: account.headers });
  expect(response.statusCode).toBe(200);
  expect(response.json()).toMatchObject({ date: '2026-11-01', completedToday: 1, totalToday: 2 });
  expect(response.json().items).toHaveLength(1);
});
