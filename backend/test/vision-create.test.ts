import { expect, test } from 'vitest';
import { expectVisionContracts } from './helpers/contracts.js';
import { now, visionFixture, visionInput } from './helpers/visions.js';

const fixture = visionFixture();

test('creates and persists the exact contract hierarchy with computed bottle data', async () => {
  const vision = await fixture.create();
  expect(fixture.planner.generatePlan).toHaveBeenCalledWith({ ...visionInput, timezone: 'Asia/Phnom_Penh', today: '2026-11-20' });
  expect(Object.keys(vision).sort()).toEqual(['id', 'title', 'description', 'targetDate', 'status',
    'feasibility', 'bottle', 'overdueTaskCount', 'createdAt', 'missions'].sort());
  expect(vision).toMatchObject({
    ...visionInput, status: 'active', createdAt: now,
    overdueTaskCount: 0, feasibility: { score: 85, suggestedTargetDate: null },
    bottle: { color: '#8B7CC8', capacity: 12, balls: 0, isFull: false }
  });
  expectVisionContracts(vision);
  expect(fixture.count('activities')).toBe(vision.bottle.capacity);
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test('handles omitted descriptions and a short target window without changing the requested date', async () => {
  const vision = await fixture.create(fixture.owner, { title: 'A gentle start', targetDate: '2026-11-20' });
  expect(vision.description).toBe('');
  expect(vision.targetDate).toBe('2026-11-20');
  expect(vision.feasibility.suggestedTargetDate).toBe('2026-11-25');
  expect(vision.missions.flatMap((mission) => mission.tasks).at(-1)?.dueDate).toBe('2026-11-25');
});

test('lists only the current user visions, without nested missions', async () => {
  const first = await fixture.create();
  const second = await fixture.create();
  const foreign = await fixture.create(fixture.other);
  const response = await fixture.server.inject({ method: 'GET', url: '/visions', headers: fixture.owner.headers });
  expect(response.statusCode).toBe(200);
  const summaries = response.json();
  expect(summaries.map((item: { id: string; }) => item.id).sort()).toEqual([first.id, second.id].sort());
  expect(summaries.some((item: { id: string; }) => item.id === foreign.id)).toBe(false);
  for (const summary of summaries) {
    expect(summary).not.toHaveProperty('missions');
    expect(summary.bottle).toEqual(first.bottle);
  }
});

test('returns an empty list for a user without visions', async () => {
  expect((await fixture.server.inject({ method: 'GET', url: '/visions', headers: fixture.owner.headers })).json()).toEqual([]);
});
