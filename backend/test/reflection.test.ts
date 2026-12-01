import { randomUUID } from 'node:crypto';
import { expect, test } from 'vitest';
import { completeResult } from './helpers/completion.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

function reflect(activityId: string, payload: object, user = fixture.owner) {
  return fixture.server.inject({ method: 'POST', url: `/activities/${activityId}/reflection`, headers: user.headers, payload });
}

test('reflection saves optional text against the authenticated user and completed activity', async () => {
  const vision = await fixture.create();
  const { activity } = firstStep(vision);
  await completeResult(fixture, activity.id);
  expect(fixture.db.prepare('SELECT id FROM reflections').all()).toEqual([]);
  const text = "I showed up. '); DROP TABLE users; --";
  const response = await reflect(activity.id, { text });
  expect(response.statusCode).toBe(201);
  expect(response.json()).toEqual({ id: expect.any(String) });
  expect(response.json().id).toMatch(/^[0-9a-f-]{36}$/);
  expect(fixture.db.prepare('SELECT * FROM reflections WHERE id = ?').get(response.json().id)).toEqual({
    id: response.json().id, user_id: fixture.owner.id, activity_id: activity.id, text, created_at: now,
  });
  expect(fixture.db.prepare('SELECT xp FROM users WHERE id = ?').get(fixture.owner.id)).toEqual({ xp: 10 });
});

test('reflection validates the one-to-one-thousand character limit and rejects mass assignment', async () => {
  const { activity } = firstStep(await fixture.create());
  await completeResult(fixture, activity.id);
  for (const payload of [{ text: '' }, { text: 'x'.repeat(1001) }, {}, { text: 10 },
    { text: 'A step', userId: fixture.other.id }, { text: 'A step', activityId: randomUUID() }]) {
    expect((await reflect(activity.id, payload)).statusCode).toBe(400);
  }
  expect((await reflect(activity.id, { text: 'x' })).statusCode).toBe(201);
  expect((await reflect(activity.id, { text: 'x'.repeat(1000) })).statusCode).toBe(201);
  expect(fixture.db.prepare('SELECT id FROM reflections').all()).toHaveLength(2);
});

test('reflection requires authentication and returns 404 for foreign and missing activities', async () => {
  const { activity } = firstStep(await fixture.create());
  const url = `/activities/${activity.id}/reflection`;
  expect((await fixture.server.inject({ method: 'POST', url, payload: { text: 'A step' } })).statusCode).toBe(401);
  expect((await reflect(activity.id, { text: 'A step' }, fixture.other)).statusCode).toBe(404);
  expect((await reflect(randomUUID(), { text: 'A step' })).statusCode).toBe(404);
  expect((await reflect('invalid', { text: 'A step' })).statusCode).toBe(400);
  expect((await reflect(`${activity.id}?unexpected=yes`, { text: 'A step' })).statusCode).toBe(400);
  expect(fixture.db.prepare('SELECT id FROM reflections').all()).toEqual([]);
});
