import { expect, test, vi } from 'vitest';
import { REFLECTION_PROMPTS } from '../src/shared/constants.js';
import { completeResult } from './helpers/completion.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const clock = () => new Date('2026-11-20T18:00:00Z');
const pick = vi.fn((messages: readonly string[]) => messages[messages.length - 1]);
const fixture = visionFixture({ clock, pick });

test('completion uses the injected clock and picker for timestamps, streak, and messages', async () => {
  const vision = await fixture.create();
  vi.setSystemTime(new Date('2026-11-19T12:00:00Z'));
  const result = await completeResult(fixture, firstStep(vision).activity.id);
  expect(result.activity.completedAt).toBe('2026-11-20T18:00:00.000Z');
  expect(result.encouragement).toBe('Progress, not perfection.');
  expect(result.reflectionPrompt).toBe(REFLECTION_PROMPTS.at(-1));
  expect(pick).toHaveBeenCalledTimes(2);
  expect(fixture.db.prepare('SELECT last_active_date FROM users WHERE id = ?').get(fixture.owner.id))
    .toEqual({ last_active_date: '2026-11-21' });
  const today = await fixture.server.inject({ method: 'GET', url: '/today', headers: fixture.owner.headers });
  expect(today.json()).toMatchObject({ date: '2026-11-21', completedToday: 1 });
});
