import { z } from 'zod';
import { dateOnly, description, title } from '../../shared/validate.js';
import type { Activity } from '../activities/activities.schemas.js';

export const createVision = z.object({ title, description: description.optional(), targetDate: dateOnly }).strict();
export const patchVision = z.object({
  title: title.optional(), description: description.optional(), targetDate: dateOnly.optional(),
  bottleColor: z.string().trim().min(1).optional(),
  status: z.enum(['active', 'completed', 'archived']).optional(),
}).strict();
export const patchMission = z.object({ title: title.optional(), description: description.optional() }).strict();
export const createTask = z.object({ title, description: description.optional(), dueDate: dateOnly }).strict();
export const patchTask = createTask.partial();
export type VisionInput = z.infer<typeof createVision>;
export type VisionPatch = z.infer<typeof patchVision>;
export type MissionPatch = z.infer<typeof patchMission>;
export type TaskInput = z.infer<typeof createTask>;
export type TaskPatch = z.infer<typeof patchTask>;

export interface Task {
  id: string; missionId: string; title: string; description: string;
  position: number; dueDate: string; completedAt: string | null; activities: Activity[];
}
export interface Mission {
  id: string; visionId: string; title: string; description: string;
  position: number; startDate: string; endDate: string; tasks: Task[];
}
export interface VisionSummary {
  id: string; title: string; description: string; targetDate: string;
  status: 'active' | 'completed' | 'archived';
  feasibility: { score: number; note: string; suggestedTargetDate: string | null; };
  bottle: { color: string; capacity: number; balls: number; isFull: boolean; };
  overdueTaskCount: number; createdAt: string;
}
export interface Vision extends VisionSummary { missions: Mission[]; }
