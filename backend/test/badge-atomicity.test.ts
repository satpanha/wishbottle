import { expect, test, vi } from 'vitest';
import { complete, completionSnapshot, singleActivityVision } from './helpers/completion.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const pick = vi.fn((messages: readonly string[]) => messages[0]);
const fixture = visionFixture({ pick });

test('rolls back newly earned badges with the existing completion transaction', async () => {
  const { activity } = await singleActivityVision(fixture);
  const before = completionSnapshot(fixture);
  pick.mockImplementationOnce(() => { throw new Error('response failure'); });
  expect((await complete(fixture, activity.id)).statusCode).toBe(500);
  expect(fixture.db.prepare('SELECT * FROM badges').all()).toEqual([]);
  expect(completionSnapshot(fixture)).toEqual(before);
});

test('rolls back a reflection if its badge persistence fails', async () => {
  const { activity } = firstStep(await fixture.create());
  for (let index = 0; index < 4; index++) {
    await fixture.server.inject({ method: 'POST', url: `/activities/${activity.id}/reflection`,
      headers: fixture.owner.headers, payload: { text: 'I tried.' } });
  }
  fixture.db.exec(`CREATE TRIGGER fail_badge BEFORE INSERT ON badges
    BEGIN SELECT RAISE(ABORT, 'private badge error'); END;`);
  const response = await fixture.server.inject({ method: 'POST', url: `/activities/${activity.id}/reflection`,
    headers: fixture.owner.headers, payload: { text: 'I tried again.' } });
  expect(response.statusCode).toBe(500);
  expect(response.body).not.toContain('private badge error');
  expect(fixture.db.prepare('SELECT id FROM reflections').all()).toHaveLength(4);
  expect(fixture.db.prepare('SELECT * FROM badges').all()).toEqual([]);
});
