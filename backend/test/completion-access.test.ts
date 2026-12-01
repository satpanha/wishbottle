import { randomUUID } from 'node:crypto';
import { expect, test } from 'vitest';
import { complete, completeResult, completionSnapshot } from './helpers/completion.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('completion rejects a second completion with 409 and preserves all stored state', async () => {
  const vision = await fixture.create();
  const { activity } = firstStep(vision);
  await completeResult(fixture, activity.id);
  const before = completionSnapshot(fixture);
  const response = await complete(fixture, activity.id);
  expect(response.statusCode).toBe(409);
  expect(response.json().error.code).toBe('ALREADY_COMPLETED');
  expect(completionSnapshot(fixture)).toEqual(before);
});

test('completion uses shared ownership checks for another user and nonexistent activities', async () => {
  const vision = await fixture.create();
  const { activity } = firstStep(vision);
  const before = completionSnapshot(fixture);
  expect((await complete(fixture, activity.id, fixture.other)).statusCode).toBe(404);
  expect((await complete(fixture, randomUUID())).statusCode).toBe(404);
  expect(completionSnapshot(fixture)).toEqual(before);
});

test('completion requires authentication and validates params, bodies, and queries', async () => {
  const vision = await fixture.create();
  const url = `/activities/${firstStep(vision).activity.id}/complete`;
  expect((await fixture.server.inject({ method: 'POST', url })).statusCode).toBe(401);
  for (const options of [
    { url: '/activities/not-a-uuid/complete' }, { url: `${url}?userId=forged` },
    { url, payload: { userId: fixture.other.id } }, { url, payload: { xp: 100 } },
    { url, payload: 'null', headers: { ...fixture.owner.headers, 'content-type': 'application/json' } },
  ]) {
    const response = await fixture.server.inject({ method: 'POST', headers: fixture.owner.headers, ...options });
    expect(response.statusCode).toBe(400);
  }
  expect((await fixture.server.inject({ method: 'POST', url, headers: fixture.owner.headers, payload: {} })).statusCode).toBe(200);
});
