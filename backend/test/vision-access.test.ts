import { randomUUID } from 'node:crypto';
import { expect, test } from 'vitest';
import { visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

const resourceRoutes = [
  ['GET', '/visions/VISION'], ['PATCH', '/visions/VISION'], ['DELETE', '/visions/VISION'],
  ['PATCH', '/missions/MISSION'], ['DELETE', '/missions/MISSION'], ['POST', '/missions/MISSION/tasks'],
  ['PATCH', '/tasks/TASK'], ['DELETE', '/tasks/TASK'], ['POST', '/tasks/TASK/activities'],
  ['PATCH', '/activities/ACTIVITY'], ['DELETE', '/activities/ACTIVITY'],
] as const;

test.each(resourceRoutes)('returns 404 for another user on %s %s', async (method, path) => {
  const vision = await fixture.create();
  const mission = vision.missions[0];
  const task = mission.tasks[0];
  const url = path.replace('VISION', vision.id).replace('MISSION', mission.id)
    .replace('TASK', task.id).replace('ACTIVITY', task.activities[0].id);
  const response = await fixture.server.inject({
    method, url, headers: fixture.other.headers,
    ...(method === 'PATCH' || method === 'POST' ? { payload: { title: 'Unauthorized change', ...(path.endsWith('/tasks') ? { dueDate: '2026-11-21' } : {}) } } : {})
  });
  expect(response.statusCode).toBe(404);
  expect(response.json()).toEqual({ error: { code: 'NOT_FOUND', message: 'The requested resource was not found.' } });
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test('requires authentication on every T2 endpoint', async () => {
  for (const [method, url] of [...resourceRoutes, ['GET', '/visions'], ['POST', '/visions']] as const) {
    const response = await fixture.server.inject({ method, url });
    expect(response.statusCode, `${method} ${url}`).toBe(401);
    expect(response.json().error.code).toBe('UNAUTHORIZED');
  }
});

test('returns 404 for missing resources and 400 for malformed identifiers', async () => {
  expect((await fixture.fetch(randomUUID())).statusCode).toBe(404);
  expect((await fixture.fetch('not-a-uuid')).statusCode).toBe(400);
});
