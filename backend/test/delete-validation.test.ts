import { expect, test } from 'vitest';
import type { Vision } from '../src/modules/visions/visions.schemas.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();
const resources = ['visions', 'missions', 'tasks', 'activities'] as const;
type Resource = typeof resources[number];

function deletionUrl(resource: Resource, vision: Vision) {
  const { mission, task, activity } = firstStep(vision);
  const ids = { visions: vision.id, missions: mission.id, tasks: task.id, activities: activity.id };
  return `/${resource}/${ids[resource]}`;
}

test.each(resources)('rejects undeclared DELETE /%s body fields before changing data', async (resource) => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({
    method: 'DELETE', url: deletionUrl(resource, vision), headers: fixture.owner.headers,
    payload: { userId: fixture.other.id, xp: 1000 },
  });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test.each(['null', '[]', '"unexpected"'])('rejects a non-object DELETE body: %s', async (payload) => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({
    method: 'DELETE', url: deletionUrl('visions', vision),
    headers: { ...fixture.owner.headers, 'content-type': 'application/json' }, payload,
  });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test.each(resources.flatMap((resource) => [
  { resource, payload: undefined }, { resource, payload: {} },
]))('allows DELETE /$resource with an empty body: $payload', async ({ resource, payload }) => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({
    method: 'DELETE', url: deletionUrl(resource, vision), headers: fixture.owner.headers, payload,
  });
  expect(response.statusCode).toBe(204);
});
