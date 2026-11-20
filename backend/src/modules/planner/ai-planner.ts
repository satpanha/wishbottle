import type { Plan } from './planner.schemas.js';

export type { Plan } from './planner.schemas.js';
export interface PlanInput {
  title: string; description: string; targetDate: string; today: string;
  timezone: string; completedSummary?: string[];
}
export interface AiPlanner { generatePlan(input: PlanInput): Promise<Plan>; }
