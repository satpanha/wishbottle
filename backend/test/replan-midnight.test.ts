import { expect, test } from 'vitest';
import { completionSnapshot } from './helpers/completion.js';
import { pendingReplan, progressSnapshot } from './helpers/replan.js';
import { now, visionFixture } from './helpers/visions.js';

let clockValue = new Date(now);
const fixture = visionFixture({ clock: () => clockValue });

test('returns 409 without saving when the injected clock crosses the user local midnight', async () => {
  clockValue = new Date('2026-11-20T16:59:50.000Z');
  const vision = await fixture.create();
  const before = { completion: completionSnapshot(fixture), progress: progressSnapshot(fixture) };
  const pending = await pendingReplan(fixture, vision.id);
  clockValue = new Date('2026-11-20T17:00:10.000Z');
  const atNewDate = (await fixture.fetch(vision.id)).json();
  pending.release();
  expect((await pending.response).statusCode).toBe(409);
  expect((await fixture.fetch(vision.id)).json()).toEqual(atNewDate);
  expect({ completion: completionSnapshot(fixture), progress: progressSnapshot(fixture) }).toEqual(before);
});
