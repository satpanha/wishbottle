import { expect, test, vi } from 'vitest';
import { visionFixture, visionInput } from './helpers/visions.js';

const fixture = visionFixture();

test.each(['2026-11-19', '2025-11-20'])('rejects past target date %s before calling the planner or saving rows', async (targetDate) => {
  const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers,
    payload: { ...visionInput, targetDate } });
  expect(response.statusCode).toBe(400);
  expect(response.json()).toEqual({ error: { code: 'VALIDATION_ERROR', message: 'Target date must be today or later.' } });
  expect(fixture.planner.generatePlan).not.toHaveBeenCalled();
  for (const table of ['visions', 'missions', 'tasks', 'activities'] as const) expect(fixture.count(table)).toBe(0);
});

test('rejects a past target date patch without applying any other fields', async () => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.owner.headers,
    payload: { title: 'Must not be saved', targetDate: '2026-11-19' } });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(1);
});

test.each(['2026-11-20', '2026-12-20'])('accepts target date %s on creation and patch', async (targetDate) => {
  const vision = await fixture.create(fixture.owner, { ...visionInput, targetDate });
  expect(vision.targetDate).toBe(targetDate);
  const response = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.owner.headers,
    payload: { targetDate } });
  expect(response.statusCode).toBe(200);
  expect(response.json().targetDate).toBe(targetDate);
});

test.each([
  { label: 'ahead of UTC', timezone: 'Asia/Phnom_Penh', instant: '2026-11-20T18:00:00Z', targetDate: '2026-11-20', valid: false },
  { label: 'behind UTC', timezone: 'America/Los_Angeles', instant: '2026-11-20T00:30:00Z', targetDate: '2026-11-19', valid: true },
])('validates creation and patch against the user date $label', async ({ timezone, instant, targetDate, valid }) => {
  const user = fixture.account(timezone);
  const vision = await fixture.create(user);
  vi.setSystemTime(new Date(instant));
  const creation = await fixture.server.inject({ method: 'POST', url: '/visions', headers: user.headers,
    payload: { ...visionInput, targetDate } });
  const patch = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: user.headers,
    payload: { targetDate } });
  expect(creation.statusCode).toBe(valid ? 201 : 400);
  expect(patch.statusCode).toBe(valid ? 200 : 400);
  expect((await fixture.fetch(vision.id, user)).json().targetDate).toBe(valid ? targetDate : vision.targetDate);
});

test('allows editing an overdue vision when the patch omits its target date', async () => {
  const vision = await fixture.create(fixture.owner, { ...visionInput, targetDate: '2026-11-20' });
  vi.setSystemTime(new Date('2026-11-21T12:00:00Z'));
  const response = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.owner.headers,
    payload: { title: 'Still making progress' } });
  expect(response.statusCode).toBe(200);
  expect(response.json()).toMatchObject({ title: 'Still making progress', targetDate: vision.targetDate });
});

test('checks ownership before validating a past target date patch', async () => {
  const vision = await fixture.create();
  const response = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.other.headers,
    payload: { targetDate: '2026-11-19' } });
  expect(response.statusCode).toBe(404);
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});
