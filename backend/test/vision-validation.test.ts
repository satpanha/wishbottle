import { expect, test } from 'vitest';
import { MockPlanner } from '../src/modules/planner/mock-planner.js';
import { now, visionFixture, visionInput } from './helpers/visions.js';

const fixture = visionFixture();

test.each([
  { ...visionInput, title: '' }, { ...visionInput, targetDate: '2026-02-30' },
  { ...visionInput, targetDate: '2026-1-01' }, { title: 'Missing date' },
  { ...visionInput, status: 'completed' },
])('rejects invalid creation input without running the planner (case %#)', async (payload) => {
  const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers, payload });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect(fixture.planner.generatePlan).not.toHaveBeenCalled();
  expect(fixture.count('visions')).toBe(0);
});

test('validates patches and child creation without mutating existing data', async () => {
  const vision = await fixture.create();
  const mission = vision.missions[0];
  const task = mission.tasks[0];
  const activity = task.activities[0];
  const cases = [
    ['PATCH', `/visions/${vision.id}`, { status: 'invalid' }],
    ['PATCH', `/visions/${vision.id}`, { targetDate: '2026-02-29' }],
    ['PATCH', `/visions/${vision.id}`, { userId: fixture.other.id }],
    ['PATCH', `/missions/${mission.id}`, { title: ' ' }],
    ['PATCH', `/tasks/${task.id}`, { dueDate: '2026-04-31' }],
    ['PATCH', `/activities/${activity.id}`, { estimatedMinutes: 4 }],
    ['PATCH', `/activities/${activity.id}`, { estimatedMinutes: 31 }],
    ['PATCH', `/activities/${activity.id}`, { estimatedMinutes: 5.5 }],
    ['PATCH', `/activities/${activity.id}`, { completedAt: now }],
    ['POST', `/missions/${mission.id}/tasks`, { title: 'Missing due date' }],
    ['POST', `/tasks/${task.id}/activities`, { title: 'Bad length', estimatedMinutes: '10' }],
  ] as const;
  for (const [method, url, payload] of cases) {
    const response = await fixture.server.inject({ method, url, headers: fixture.owner.headers, payload });
    expect(response.statusCode, url).toBe(400);
    expect(response.json().error.code).toBe('VALIDATION_ERROR');
  }
  expect((await fixture.fetch(vision.id)).json()).toEqual(vision);
});

test('validates planner output before saving any rows', async () => {
  const invalid = await new MockPlanner().generatePlan({ ...visionInput, today: '2026-11-20', timezone: 'Asia/Phnom_Penh' });
  invalid.missions[1].title = null as unknown as string;
  fixture.planner.generatePlan.mockResolvedValueOnce(invalid);
  const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers, payload: visionInput });
  expect(response.statusCode).toBe(500);
  expect(response.json().error.code).toBe('INTERNAL_ERROR');
  for (const table of ['visions', 'missions', 'tasks', 'activities'] as const) expect(fixture.count(table)).toBe(0);
});

test('rolls back the entire hierarchy if a later mission insert fails', async () => {
  fixture.db.exec(`CREATE TRIGGER reject_second_mission BEFORE INSERT ON missions
    WHEN NEW.position = 1 BEGIN SELECT RAISE(ABORT, 'test insert failure'); END`);
  const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers, payload: visionInput });
  expect(response.statusCode).toBe(500);
  expect(response.body).not.toContain('test insert failure');
  for (const table of ['visions', 'missions', 'tasks', 'activities'] as const) expect(fixture.count(table)).toBe(0);
});

test('treats SQL-like text as data', async () => {
  const title = "Goal'); DROP TABLE users; --";
  const vision = await fixture.create(fixture.owner, { ...visionInput, title });
  expect(vision.title).toBe(title);
  expect(fixture.db.prepare('SELECT COUNT(*) AS count FROM users').get()).toEqual({ count: 2 });
});

test.each([{ ...visionInput, title: 'a'.repeat(201) }, { ...visionInput, description: 'a'.repeat(2001) }])(
  'enforces input size limits (case %#)', async (payload) => {
    const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers, payload });
    expect(response.statusCode).toBe(400);
    expect(fixture.count('visions')).toBe(0);
  },
);

test('does not save a vision if the planner fails', async () => {
  fixture.planner.generatePlan.mockRejectedValueOnce(new Error('Planner unavailable'));
  const response = await fixture.server.inject({ method: 'POST', url: '/visions', headers: fixture.owner.headers, payload: visionInput });
  expect(response.statusCode).toBe(500);
  expect(fixture.count('visions')).toBe(0);
});
