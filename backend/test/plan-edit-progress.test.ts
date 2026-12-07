import { expect, test } from 'vitest';
import { completeResult, singleActivityVision } from './helpers/completion.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

async function remove(kind: string, id: string) {
  const result = await fixture.server.inject({ method: 'DELETE', url: `/${kind}/${id}`, headers: fixture.owner.headers });
  expect(result.statusCode).toBe(204);
}

test('deleting an incomplete activity completes its task without awarding progress', async () => {
  const vision = await fixture.create();
  const { task, activity } = firstStep(vision);
  await completeResult(fixture, activity.id);
  await remove('activities', task.activities[1].id);
  const saved = (await fixture.fetch(vision.id)).json();
  expect(saved.missions[0].tasks[0].completedAt).toBe(now);
  expect(saved.bottle).toMatchObject({ balls: 1, capacity: 11, isFull: false });
  const profile = await fixture.server.inject({ method: 'GET', url: '/me', headers: fixture.owner.headers });
  expect(profile.json()).toMatchObject({ xp: 10, currentStreak: 1 });
});

test('deleting remaining incomplete missions marks the bottle completed without bonuses', async () => {
  const vision = await fixture.create();
  for (const task of vision.missions[0].tasks) {
    for (const activity of task.activities) await completeResult(fixture, activity.id);
  }
  await remove('missions', vision.missions[1].id);
  expect((await fixture.fetch(vision.id)).json()).toMatchObject({ status: 'completed', bottle: { isFull: true } });
  const profile = await fixture.server.inject({ method: 'GET', url: '/me', headers: fixture.owner.headers });
  expect(profile.json()).toMatchObject({ xp: 120, currentStreak: 1 });
  expect(profile.json().badges.map((badge: { code: string }) => badge.code)).toEqual(['first_ball']);
});

test('deleting incomplete tasks fills once; added work never reopens or grants a bottle bonus', async () => {
  const vision = await fixture.create();
  const { task } = firstStep(vision);
  for (const activity of task.activities) await completeResult(fixture, activity.id);
  const tasks = vision.missions.flatMap((mission) => mission.tasks);
  for (const other of tasks.slice(1)) await remove('tasks', other.id);
  expect((await fixture.fetch(vision.id)).json().status).toBe('completed');
  const added = await fixture.server.inject({ method: 'POST', url: `/tasks/${task.id}/activities`,
    headers: fixture.owner.headers, payload: { title: 'Another step' } });
  expect(added.statusCode).toBe(201);
  expect((await fixture.fetch(vision.id)).json()).toMatchObject({ status: 'completed', bottle: { isFull: false } });
  const result = await completeResult(fixture, added.json().id as string);
  expect(result).toMatchObject({ xpGained: 30, bottle: { justFilled: false }, newBadges: [] });
});

test('removing the last activity clears task completion and keeps zero capacity unfilled', async () => {
  const { vision, task, activity } = await singleActivityVision(fixture);
  await completeResult(fixture, activity.id);
  await remove('activities', activity.id);
  const saved = (await fixture.fetch(vision.id)).json();
  expect(saved.missions[0].tasks.find((item: { id: string }) => item.id === task.id).completedAt).toBeNull();
  expect(saved.bottle).toMatchObject({ capacity: 0, balls: 0, isFull: false });
  expect(saved.status).toBe('completed');
});

test('today retains the completed count after filling the bottle', async () => {
  const { activity } = await singleActivityVision(fixture);
  await completeResult(fixture, activity.id);
  const response = await fixture.server.inject({ method: 'GET', url: '/today', headers: fixture.owner.headers });
  expect(response.json()).toEqual({ date: '2026-11-20', completedToday: 1, totalToday: 1, items: [] });
});
