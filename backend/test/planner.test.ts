import { afterEach, expect, test, vi } from 'vitest';
import type { PlanInput } from '../src/modules/planner/ai-planner.js';
import { MockPlanner } from '../src/modules/planner/mock-planner.js';
import { todayInTimezone } from '../src/shared/dates.js';
import { dateOnly } from '../src/shared/validate.js';
import { expectValidPlan } from './helpers/plan.js';

const planner = new MockPlanner();
const input: PlanInput = {
  title: 'Learn basic English', description: '',
  today: '2026-11-20', targetDate: '2026-12-20', timezone: 'Asia/Phnom_Penh',
};

test.each([
  ['2026-11-20', '2026-11-01'],
  ['2026-11-20', '2026-11-20'],
  ['2026-11-20', '2026-11-21'],
  ['2026-11-20', '2026-11-24'],
  ['2026-11-20', '2026-11-25'],
  ['2026-11-20', '2026-11-26'],
  ['2026-11-20', '2026-12-20'],
  ['2028-02-27', '2028-03-03'],
  ['2026-12-29', '2027-01-03'],
  ['2026-11-20', '2030-11-20'],
])('obeys every planner constraint between %s and %s', async (today, targetDate) => {
  const request = { ...input, today, targetDate };
  expectValidPlan(await planner.generatePlan(request), request);
});

test('is deterministic from the title and dates, independent of clock and optional context', async () => {
  const original = await planner.generatePlan(input);
  const again = await new MockPlanner().generatePlan({
    ...input, description: 'Different context', timezone: 'America/New_York',
    completedSummary: ['A completed step'],
  });
  expect(again).toEqual(original);
  const changed = await planner.generatePlan({ ...input, title: 'Learn to cook' });
  expect(changed).not.toEqual(original);
});

test('suggests exactly enough dates for six daily tasks when the requested window is short', async () => {
  const plan = await planner.generatePlan({ ...input, targetDate: input.today });
  expect(plan.feasibility.suggestedTargetDate).toBe('2026-11-25');
  expect(plan.missions.flatMap((mission) => mission.tasks.map((task) => task.dueDate)))
    .toEqual(['2026-11-20', '2026-11-21', '2026-11-22', '2026-11-23', '2026-11-24', '2026-11-25']);
});

test.each(['2026-02-29', '2026-04-31', '2026-13-01', '2026-11-00', '2026-1-02',
  '2026-11-20T00:00:00Z', 'invalid'])('rejects invalid date-only input: %s', (date) => {
    expect(dateOnly.safeParse(date).success).toBe(false);
  });

afterEach(() => vi.useRealTimers());

test('uses the user timezone at midnight and during daylight-saving transitions', () => {
  vi.useFakeTimers({ toFake: ['Date'] });
  vi.setSystemTime(new Date('2026-11-20T18:00:00.000Z'));
  expect(todayInTimezone('Asia/Phnom_Penh', new Date())).toBe('2026-11-21');
  expect(todayInTimezone('America/Los_Angeles', new Date())).toBe('2026-11-20');
  vi.setSystemTime(new Date('2026-03-08T07:30:00.000Z'));
  expect(todayInTimezone('America/Los_Angeles', new Date())).toBe('2026-03-07');
  vi.setSystemTime(new Date('2026-03-08T10:30:00.000Z'));
  expect(todayInTimezone('America/Los_Angeles', new Date())).toBe('2026-03-08');
});
