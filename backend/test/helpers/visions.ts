import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, expect, vi } from 'vitest';
import type { AppConfig } from '../../src/config.js';
import type { PlanInput } from '../../src/modules/planner/ai-planner.js';
import { MockPlanner } from '../../src/modules/planner/mock-planner.js';
import type { Vision } from '../../src/modules/visions/visions.schemas.js';
import { createTestApp } from './app.js';
import type { Clock } from '../../src/shared/dates.js';
import type { MessagePicker } from '../../src/shared/random.js';
import { countRows } from './database.js';

export const now = '2026-11-20T12:00:00.000Z';
export const visionInput = { title: 'Learn basic English', description: 'A little practice each day', targetDate: '2026-12-20' };
type Account = { id: string; headers: { authorization: string; }; };

export function firstStep(vision: Vision) {
  const mission = vision.missions[0];
  const task = mission.tasks[0];
  return { mission, task, activity: task.activities[0] };
}

function testPlanner() {
  const mock = new MockPlanner();
  return { generatePlan: vi.fn((input: PlanInput) => mock.generatePlan(input)) };
}

export function visionFixture(options: { clock?: Clock; pick?: MessagePicker; config?: Partial<AppConfig>; } = {}) {
  let context: ReturnType<typeof createTestApp>;
  let planner: ReturnType<typeof testPlanner>;
  let owner: Account;
  let other: Account;
  function account(timezone = 'Asia/Phnom_Penh'): Account {
    const id = randomUUID();
    context.db.prepare('INSERT INTO users (id, email, password_hash, name, timezone, created_at) VALUES (?, ?, ?, ?, ?, ?)')
      .run(id, `${id}@example.com`, 'unused-login-hash', 'Alex', timezone, now);
    return { id, headers: { authorization: `Bearer ${context.server.jwt.sign({ id })}` } };
  }
  beforeEach(async () => {
    vi.useFakeTimers({ toFake: ['Date'] }); vi.setSystemTime(new Date(now));
    planner = testPlanner(); context = createTestApp({ ...options, planner }); await context.server.ready();
    owner = account(); other = account();
  });
  afterEach(async () => { await context.server.close(); vi.useRealTimers(); });
  return fixtureActions(() => ({ context, planner, owner, other }), account);
}

function fixtureActions(state: () => {
  context: ReturnType<typeof createTestApp>; planner: ReturnType<typeof testPlanner>; owner: Account; other: Account;
}, account: (timezone?: string) => Account) {
  async function create(user = state().owner, payload: object = visionInput) {
    const response = await state().context.server.inject({ method: 'POST', url: '/visions', headers: user.headers, payload });
    expect(response.statusCode).toBe(201);
    return response.json<Vision>();
  }
  async function fetch(id: string, user = state().owner) {
    return state().context.server.inject({ method: 'GET', url: `/visions/${id}`, headers: user.headers });
  }
  return {
    create, fetch, account,
    count: (table: 'visions' | 'missions' | 'tasks' | 'activities') => countRows(state().context.db, table),
    get server() { return state().context.server; }, get db() { return state().context.db; },
    get planner() { return state().planner; }, get owner() { return state().owner; }, get other() { return state().other; }
  };
}
