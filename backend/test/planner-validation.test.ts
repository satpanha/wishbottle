import { expect, test } from 'vitest';
import type { Plan, PlanInput } from '../src/modules/planner/ai-planner.js';
import { MockPlanner } from '../src/modules/planner/mock-planner.js';
import { validatePlan } from '../src/modules/planner/planner.schemas.js';

const input: PlanInput = {
  title: 'A small goal', description: '', today: '2026-11-20',
  targetDate: '2026-12-20', timezone: 'Asia/Phnom_Penh'
};

const mutations: Array<[string, (plan: Plan) => unknown]> = [
  ['unknown fields', (plan) => ({ ...plan, surprise: true })],
  ['missing missions', (plan) => ({ ...plan, missions: [] })],
  ['too many missions', (plan) => ({ ...plan, missions: Array(5).fill(plan.missions[0]) })],
  ['invalid score', (plan) => ({ ...plan, feasibility: { ...plan.feasibility, score: 101 } })],
  ['invalid minutes', (plan) => { plan.missions[0].tasks[0].activities[0].estimatedMinutes = 31; return plan; }],
  ['duplicate daily tasks', (plan) => { plan.missions[0].tasks[1].dueDate = plan.missions[0].tasks[0].dueDate; return plan; }],
  ['outside the date window', (plan) => { plan.missions[0].startDate = '2026-11-19'; return plan; }],
  ['task outside its mission', (plan) => { plan.missions[0].tasks[0].dueDate = '2026-12-20'; return plan; }],
];

test.each(mutations)('rejects planner output with %s', async (_name, mutate) => {
  const plan = await new MockPlanner().generatePlan(input);
  expect(() => validatePlan(mutate(plan), input)).toThrow('Something went wrong');
});

test('rejects valid individual missions exceeding the total activity cap', async () => {
  const request = { ...input, targetDate: '2026-12-31' };
  const plan = await new MockPlanner().generatePlan(request);
  plan.missions = Array.from({ length: 4 }, (_, mission) => ({
    ...plan.missions[0],
    startDate: request.today, endDate: request.targetDate,
    tasks: Array.from({ length: 7 }, (_, day) => ({
      ...plan.missions[0].tasks[0],
      dueDate: `2026-12-${String(mission * 7 + day + 1).padStart(2, '0')}`,
      activities: Array(4).fill(plan.missions[0].tasks[0].activities[0]),
    })),
  }));
  expect(() => validatePlan(plan, request)).toThrow();
});

test('accepts maximum-length goal titles from the default planner', async () => {
  const request = { ...input, title: 'a'.repeat(200) };
  const plan = await new MockPlanner().generatePlan(request);
  expect(validatePlan(plan, request)).toEqual(plan);
});

