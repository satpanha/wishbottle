import { DEFAULTS, LIMITS, PLANNING } from '../src/shared/constants.js';
import { randomUUID } from 'node:crypto';
import { expect, test } from 'vitest';
import { plannerUserData } from '../src/modules/planner/planner.prompt.js';
import type { PlanInput } from '../src/modules/planner/ai-planner.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';
import { replan } from './helpers/replan.js';

const fixture = visionFixture();
const historyCount = 10_000;

function insertCompletedHistory(taskId: string) {
  const insert = fixture.db.prepare(`INSERT INTO activities
    (id, task_id, title, estimated_minutes, position, completed_at) VALUES (?, ?, ?, ?, ?, ?)`);
  fixture.db.transaction(() => {
    for (let index = 0; index < historyCount; index++) insert.run(randomUUID(), taskId, 'x'.repeat(LIMITS.title), DEFAULTS.estimatedMinutes, index + LIMITS.minActivities, now);
  })();
}

function expectBudget(input: PlanInput) {
  const prompt = plannerUserData(input);
  const parsed = JSON.parse(prompt) as { untrustedGoalData: { completedSummary: string[]; }; };
  const titles = parsed.untrustedGoalData.completedSummary.filter((title) => !/^and \d+ more completed$/.test(title));
  expect(titles.length).toBeLessThanOrEqual(PLANNING.completedTitles);
  expect(prompt.length).toBeLessThanOrEqual(PLANNING.userPromptCharacters);
  expect(parsed.untrustedGoalData.completedSummary.at(-1)).toBe(`and ${historyCount - titles.length} more completed`);
}

test('bounds a 10,000-activity history before passing it to the injected planner', async () => {
  const vision = await fixture.create();
  insertCompletedHistory(firstStep(vision).task.id);
  await replan(fixture, vision.id);
  const input = fixture.planner.generatePlan.mock.calls.at(-1)![0];
  const summary = input.completedSummary!;
  expect(summary.length).toBeLessThanOrEqual(PLANNING.completedTitles + 1);
  expect(JSON.stringify(summary).length).toBeLessThanOrEqual(PLANNING.userPromptCharacters);
  expectBudget(input);
});

test('bounds the serialized user prompt including JSON escaping and maximum goal lengths', () => {
  expectBudget({ title: 'x'.repeat(LIMITS.title), description: '\n'.repeat(LIMITS.description), timezone: 'Asia/Phnom_Penh',
    today: '2026-11-20', targetDate: '2026-12-20', completedSummary: Array(historyCount).fill('"'.repeat(LIMITS.title)) });
});
