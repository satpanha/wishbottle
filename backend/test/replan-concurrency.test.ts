import { expect, test } from 'vitest';
import { completeResult, completionSnapshot } from './helpers/completion.js';
import { pendingReplan, progressSnapshot, requestReplan } from './helpers/replan.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

async function savedState(id: string) {
  return { vision: (await fixture.fetch(id)).json(), completion: completionSnapshot(fixture), progress: progressSnapshot(fixture) };
}

async function expectConflict(pending: Awaited<ReturnType<typeof pendingReplan>>, id: string) {
  const before = await savedState(id);
  pending.release();
  expect((await pending.response).statusCode).toBe(409);
  expect(await savedState(id)).toEqual(before);
}

test('rejects a second simultaneous replan before the provider and keeps the successful plan', async () => {
  const vision = await fixture.create();
  const pending = await pendingReplan(fixture, vision.id);
  const second = await requestReplan(fixture, vision.id);
  pending.release();
  const first = await pending.response;
  expect([first.statusCode, second.statusCode]).toEqual([200, 409]);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(2);
  expect((await fixture.fetch(vision.id)).json()).toEqual(first.json());
});

test('rejects stale planning after a target-date PATCH without overwriting it', async () => {
  const vision = await fixture.create();
  const pending = await pendingReplan(fixture, vision.id);
  const patch = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.owner.headers,
    payload: { targetDate: '2027-03-01' } });
  expect(patch.statusCode).toBe(200);
  await expectConflict(pending, vision.id);
});

test('rejects stale planning after a completion without changing the newly completed work or progress', async () => {
  const vision = await fixture.create();
  const pending = await pendingReplan(fixture, vision.id);
  await completeResult(fixture, firstStep(vision).activity.id);
  await expectConflict(pending, vision.id);
});

test('rejects stale planning after an activity is added', async () => {
  const vision = await fixture.create();
  const pending = await pendingReplan(fixture, vision.id);
  const added = await fixture.server.inject({ method: 'POST', url: `/tasks/${firstStep(vision).task.id}/activities`,
    headers: fixture.owner.headers, payload: { title: 'My new step' } });
  expect(added.statusCode).toBe(201);
  await expectConflict(pending, vision.id);
});

test('rejects stale planning after mission details change', async () => {
  const vision = await fixture.create();
  const pending = await pendingReplan(fixture, vision.id);
  const edited = await fixture.server.inject({ method: 'PATCH', url: `/missions/${vision.missions[0].id}`,
    headers: fixture.owner.headers, payload: { title: 'My edited mission' } });
  expect(edited.statusCode).toBe(200);
  await expectConflict(pending, vision.id);
});

test('releases the replan guard after a provider failure', async () => {
  const vision = await fixture.create();
  fixture.planner.generatePlan.mockRejectedValueOnce(new Error('private provider failure'));
  expect((await requestReplan(fixture, vision.id)).statusCode).toBe(500);
  expect((await requestReplan(fixture, vision.id)).statusCode).toBe(200);
});

test('allows a different vision to replan while the first one is waiting', async () => {
  const first = await fixture.create();
  const second = await fixture.create();
  const pending = await pendingReplan(fixture, first.id);
  const independent = await requestReplan(fixture, second.id);
  pending.release();
  expect(independent.statusCode).toBe(200);
  expect((await pending.response).statusCode).toBe(200);
});
