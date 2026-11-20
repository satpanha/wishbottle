import { expect, test, vi } from 'vitest';
import { now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('computes bottle capacity, balls, fullness, and zero-capacity behavior from current activities', async () => {
  const vision = await fixture.create();
  const activity = vision.missions[0].tasks[0].activities[0];
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?').run(now, activity.id);
  expect((await fixture.fetch(vision.id)).json().bottle).toEqual({ ...vision.bottle, balls: 1 });
  fixture.db.prepare('UPDATE activities SET completed_at = ?').run(now);
  expect((await fixture.fetch(vision.id)).json().bottle).toEqual({ ...vision.bottle, balls: 12, isFull: true });
  const listing = await fixture.server.inject({ method: 'GET', url: '/visions', headers: fixture.owner.headers });
  expect(listing.json()[0].bottle.isFull).toBe(true);
  for (const mission of vision.missions) {
    await fixture.server.inject({ method: 'DELETE', url: `/missions/${mission.id}`, headers: fixture.owner.headers });
  }
  expect((await fixture.fetch(vision.id)).json().bottle).toEqual({ ...vision.bottle, capacity: 0, balls: 0, isFull: false });
});

test('counts overdue tasks only when they contain incomplete activities', async () => {
  const vision = await fixture.create();
  const tasks = vision.missions.flatMap((mission) => mission.tasks);
  for (const index of [0, 2, 3, 5]) {
    fixture.db.prepare('UPDATE tasks SET due_date = ? WHERE id = ?').run('2026-11-19', tasks[index].id);
  }
  fixture.db.prepare('UPDATE tasks SET due_date = ? WHERE id = ?').run('2026-11-20', tasks[1].id);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE task_id = ?').run(now, tasks[2].id);
  fixture.db.prepare('DELETE FROM activities WHERE task_id = ?').run(tasks[3].id);
  fixture.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?').run(now, tasks[5].activities[0].id);
  expect((await fixture.fetch(vision.id)).json().overdueTaskCount).toBe(2);
  const listing = await fixture.server.inject({ method: 'GET', url: '/visions', headers: fixture.owner.headers });
  expect(listing.json()[0].overdueTaskCount).toBe(2);
});

test('uses each user timezone for today and overdue comparisons', async () => {
  const cambodia = await fixture.create();
  const californiaUser = fixture.account('America/Los_Angeles');
  const california = await fixture.create(californiaUser);
  vi.setSystemTime(new Date('2026-11-20T18:00:00.000Z'));
  expect((await fixture.fetch(cambodia.id)).json().overdueTaskCount).toBe(1);
  expect((await fixture.fetch(california.id, californiaUser)).json().overdueTaskCount).toBe(0);
  const created = await fixture.create(fixture.owner, { title: 'Tomorrow locally', targetDate: '2026-11-21' });
  expect(created.missions[0].tasks[0].dueDate).toBe('2026-11-21');
  expect(created.feasibility.suggestedTargetDate).toBe('2026-11-26');
});
