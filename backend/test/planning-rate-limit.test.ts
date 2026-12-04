import { expect, test, vi } from 'vitest';
import { visionFixture, visionInput } from './helpers/visions.js';

const fixture = visionFixture({ config: { aiRequests: 2, aiWindowMs: 3_600_000 } });

function create(user = fixture.owner, remoteAddress = '127.0.0.1') {
  return fixture.server.inject({ method: 'POST', url: '/visions', headers: user.headers, payload: visionInput, remoteAddress });
}

test('shares a per-user quota between create and replan, independent of IP and vision ID', async () => {
  const first = await fixture.create();
  const second = await fixture.create();
  const limited = await fixture.server.inject({ method: 'POST', url: `/visions/${second.id}/replan`,
    headers: fixture.owner.headers, remoteAddress: '192.0.2.1' });
  expect(limited.statusCode).toBe(429);
  expect(limited.json()).toEqual({ error: { code: 'RATE_LIMITED', message: 'Please try again in a moment.' } });
  expect((await create(fixture.owner, '192.0.2.2')).statusCode).toBe(429);
  expect((await create(fixture.other)).statusCode).toBe(201);
  expect((await fixture.fetch(first.id)).statusCode).toBe(200);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(3);
});

test('counts replan requests toward the same quota as vision creation', async () => {
  const vision = await fixture.create();
  const request = { method: 'POST' as const, url: `/visions/${vision.id}/replan`, headers: fixture.owner.headers };
  expect((await fixture.server.inject(request)).statusCode).toBe(200);
  expect((await fixture.server.inject(request)).statusCode).toBe(429);
  expect((await create()).statusCode).toBe(429);
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(2);
});

test('allows requests after the configured planning window expires', async () => {
  await fixture.create();
  await fixture.create();
  expect((await create()).statusCode).toBe(429);
  vi.setSystemTime(new Date('2026-11-20T14:00:00Z'));
  expect((await create()).statusCode).toBe(201);
});
