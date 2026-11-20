import { expect } from 'vitest';
import type { Plan, PlanInput } from '../../src/modules/planner/ai-planner.js';
import { dateOnly } from '../../src/shared/validate.js';

function withinWindow(date: string, request: PlanInput, end: string) {
  expect(dateOnly.safeParse(date).success).toBe(true);
  expect(date >= request.today && date <= end).toBe(true);
}

function expectMission(mission: Plan['missions'][number], request: PlanInput, end: string) {
  expect(mission.title.length).toBeGreaterThan(0);
  expect(mission.description.length).toBeGreaterThan(0);
  withinWindow(mission.startDate, request, end); withinWindow(mission.endDate, request, end);
  expect(mission.startDate <= mission.endDate).toBe(true);
  expect(mission.tasks.length).toBeGreaterThanOrEqual(3);
  expect(mission.tasks.length).toBeLessThanOrEqual(7);
  for (const task of mission.tasks) {
    withinWindow(task.dueDate, request, end);
    expect(task.dueDate >= mission.startDate && task.dueDate <= mission.endDate).toBe(true);
    expectTask(task);
  }
}

function expectTask(task: Plan['missions'][number]['tasks'][number]) {
  expect(task.title.length).toBeGreaterThan(0); expect(task.description.length).toBeGreaterThan(0);
  expect(task.activities.length).toBeGreaterThanOrEqual(2); expect(task.activities.length).toBeLessThanOrEqual(4);
  for (const activity of task.activities) {
    expect(activity.title.length).toBeGreaterThan(0);
    expect(Number.isInteger(activity.estimatedMinutes)).toBe(true);
    expect(activity.estimatedMinutes).toBeGreaterThanOrEqual(5); expect(activity.estimatedMinutes).toBeLessThanOrEqual(30);
  }
}

export function expectValidPlan(plan: Plan, request: PlanInput) {
  const end = plan.feasibility.suggestedTargetDate ?? request.targetDate;
  expect(plan.feasibility.score).toBeGreaterThanOrEqual(0); expect(plan.feasibility.score).toBeLessThanOrEqual(100);
  expect(plan.feasibility.note.length).toBeGreaterThan(0);
  expect(plan.missions.length).toBeGreaterThanOrEqual(2); expect(plan.missions.length).toBeLessThanOrEqual(4);
  const tasks = plan.missions.flatMap((mission) => mission.tasks);
  const dates = tasks.map((task) => task.dueDate);
  expect(new Set(dates).size).toBe(dates.length);
  expect(tasks.flatMap((task) => task.activities).length).toBeLessThanOrEqual(60);
  plan.missions.forEach((mission) => expectMission(mission, request, end));
}
