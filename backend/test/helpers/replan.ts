import { expect } from 'vitest';
import type { Vision } from '../../src/modules/visions/visions.schemas.js';
import type { visionFixture } from './visions.js';

type Fixture = ReturnType<typeof visionFixture>;

export async function replan(fixture: Fixture, visionId: string) {
  const response = await requestReplan(fixture, visionId);
  expect(response.statusCode).toBe(200);
  return response.json<Vision>();
}

export function progressSnapshot(fixture: Fixture) {
  return {
    user: fixture.db.prepare('SELECT xp, level, current_streak, longest_streak, last_active_date FROM users WHERE id = ?')
      .get(fixture.owner.id),
    badges: fixture.db.prepare('SELECT * FROM badges ORDER BY code').all(),
  };
}

export function requestReplan(fixture: Fixture, visionId: string) {
  return fixture.server.inject({ method: 'POST', url: `/visions/${visionId}/replan`, headers: fixture.owner.headers });
}

export async function pendingReplan(fixture: Fixture, visionId: string) {
  const generate = fixture.planner.generatePlan.getMockImplementation()!;
  let release!: () => void;
  let entered!: () => void;
  const gate = new Promise<void>((resolve) => { release = resolve; });
  const started = new Promise<void>((resolve) => { entered = resolve; });
  fixture.planner.generatePlan.mockImplementationOnce(async (input) => {
    entered();
    await gate;
    return generate(input);
  });
  const response = requestReplan(fixture, visionId);
  await started;
  return { response, release };
}
