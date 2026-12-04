import { z } from 'zod';
import { LIMITS } from '../../shared/constants.js';
import { AppError, ERROR_CODES } from '../../shared/errors.js';
import { dateOnly, description, title } from '../../shared/validate.js';
import type { PlanInput } from './ai-planner.js';

const activity = z.object({
  title, estimatedMinutes: z.number().int().min(LIMITS.minMinutes).max(LIMITS.maxMinutes),
}).strict();
const task = z.object({
  title, description, dueDate: dateOnly,
  activities: z.array(activity).min(LIMITS.minActivities).max(LIMITS.maxActivities)
}).strict();
const mission = z.object({
  title, description, startDate: dateOnly, endDate: dateOnly,
  tasks: z.array(task).min(LIMITS.minTasks).max(LIMITS.maxTasks)
}).strict();
export const planSchema = z.object({
  feasibility: z.object({
    score: z.number().min(0).max(100), note: description,
    suggestedTargetDate: dateOnly.nullable()
  }).strict(),
  missions: z.array(mission).min(LIMITS.minMissions).max(LIMITS.maxMissions),
}).strict();

export type Plan = z.infer<typeof planSchema>;

function obeysDateAndCountRules(plan: Plan, input: PlanInput) {
  const end = plan.feasibility.suggestedTargetDate ?? input.targetDate;
  const tasks = plan.missions.flatMap((item) => item.tasks);
  const dates = tasks.map((item) => item.dueDate);
  const count = tasks.reduce((total, item) => total + item.activities.length, 0);
  return new Set(dates).size === dates.length && count <= LIMITS.maxPlanActivities
    && plan.missions.every((item) => item.startDate >= input.today && item.endDate <= end
      && item.startDate <= item.endDate && item.tasks.every((day) =>
        day.dueDate >= item.startDate && day.dueDate <= item.endDate));
}

export function validatePlan(candidate: unknown, input: PlanInput): Plan {
  const parsed = planSchema.safeParse(candidate);
  if (!parsed.success || !obeysDateAndCountRules(parsed.data, input)) {
    throw new AppError(500, ERROR_CODES.internal, 'Something went wrong. Please try again.');
  }
  return parsed.data;
}
