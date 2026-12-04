import { randomUUID } from 'node:crypto';
import { expect, test } from 'vitest';
import { completeResult, singleActivityVision } from './helpers/completion.js';
import { completionSnapshot } from './helpers/completion.js';
import { visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test.each([['GET', 'share'], ['POST', 'replan']] as const)('%s /visions/:id/%s requires authentication and ownership', async (method, suffix) => {
  const vision = await fixture.create();
  const before = completionSnapshot(fixture);
  const url = `/visions/${vision.id}/${suffix}`;
  expect((await fixture.server.inject({ method, url })).statusCode).toBe(401);
  expect((await fixture.server.inject({ method, url, headers: fixture.other.headers })).statusCode).toBe(404);
  expect((await fixture.server.inject({ method, url: `/visions/${randomUUID()}/${suffix}`, headers: fixture.owner.headers })).statusCode).toBe(404);
  expect((await fixture.server.inject({ method, url: `/visions/invalid/${suffix}`, headers: fixture.owner.headers })).statusCode).toBe(400);
  expect((await fixture.server.inject({ method, url: `${url}?unexpected=1`, headers: fixture.owner.headers })).statusCode).toBe(400);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(1);
  expect(completionSnapshot(fixture)).toEqual(before);
});

test('share returns only the specified achievement fields and uses current user progress', async () => {
  const { vision, activity } = await singleActivityVision(fixture);
  await completeResult(fixture, activity.id);
  const response = await fixture.server.inject({ method: 'GET', url: `/visions/${vision.id}/share`, headers: fixture.owner.headers });
  expect(response.statusCode).toBe(200);
  expect(response.json()).toEqual({ text: expect.stringContaining(vision.title), balls: 1, capacity: 1, level: 2, currentStreak: 1 });
});

test('replan rejects body mass assignment without invoking the planner', async () => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({ method: 'POST', url: `/visions/${vision.id}/replan`, headers: fixture.owner.headers,
    payload: { userId: fixture.other.id, targetDate: '2026-12-30' } });
  expect(response.statusCode).toBe(400);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(1);
});

test('replan leaves the saved plan intact if generated output is invalid', async () => {
  const vision = await fixture.create();
  fixture.planner.generatePlan.mockResolvedValueOnce({ feasibility: vision.feasibility, missions: [] });
  const response = await fixture.server.inject({ method: 'POST', url: `/visions/${vision.id}/replan`, headers: fixture.owner.headers });
  expect(response.statusCode).toBe(500);
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test('replan rolls back deletions if saving replacement work fails', async () => {
  const vision = await fixture.create();
  fixture.db.exec(`CREATE TRIGGER fail_mission BEFORE INSERT ON missions
    BEGIN SELECT RAISE(ABORT, 'private replan error'); END;`);
  const response = await fixture.server.inject({ method: 'POST', url: `/visions/${vision.id}/replan`, headers: fixture.owner.headers });
  expect(response.statusCode).toBe(500);
  expect(response.body).not.toContain('private replan error');
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});
