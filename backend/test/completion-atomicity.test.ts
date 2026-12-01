import { expect, test, vi } from 'vitest';
import { complete, completeResult, completionSnapshot, singleActivityVision } from './helpers/completion.js';
import { visionFixture } from './helpers/visions.js';

const pick = vi.fn((messages: readonly string[]) => messages[0]);
const fixture = visionFixture({ pick });

test('completion rolls back activity, task, bottle, and user changes when response generation fails', async () => {
  const { activity } = await singleActivityVision(fixture);
  const before = completionSnapshot(fixture);
  pick.mockImplementationOnce(() => { throw new Error('private random failure'); });
  const response = await complete(fixture, activity.id);
  expect(response.statusCode).toBe(500);
  expect(response.json()).toEqual({ error: { code: 'INTERNAL_ERROR', message: 'Something went wrong. Please try again.' } });
  expect(response.body).not.toContain('private random failure');
  expect(completionSnapshot(fixture)).toEqual(before);
  expect((await completeResult(fixture, activity.id)).xpGained).toBe(130);
});

test('completion rolls back earlier writes on a database failure and hides SQL details', async () => {
  const { activity } = await singleActivityVision(fixture);
  const before = completionSnapshot(fixture);
  fixture.db.exec(`CREATE TRIGGER fail_progress BEFORE UPDATE OF xp ON users
    BEGIN SELECT RAISE(ABORT, 'private database detail'); END;`);
  const response = await complete(fixture, activity.id);
  expect(response.statusCode).toBe(500);
  expect(response.body).not.toContain('private database detail');
  expect(completionSnapshot(fixture)).toEqual(before);
  fixture.db.exec('DROP TRIGGER fail_progress');
  expect((await completeResult(fixture, activity.id)).xpGained).toBe(130);
});

test('completion serializes duplicate submissions so only one request awards XP', async () => {
  const { activity } = await singleActivityVision(fixture);
  const responses = await Promise.all([complete(fixture, activity.id), complete(fixture, activity.id)]);
  expect(responses.map((response) => response.statusCode).sort()).toEqual([200, 409]);
  expect(fixture.db.prepare('SELECT xp FROM users WHERE id = ?').get(fixture.owner.id)).toEqual({ xp: 130 });
});
