import { z } from 'zod';
import { LIMITS } from '../../shared/constants.js';
import { title } from '../../shared/validate.js';

export const createActivity = z.object({
  title, estimatedMinutes: z.number().int().min(LIMITS.minMinutes).max(LIMITS.maxMinutes).optional(),
}).strict();
export const patchActivity = createActivity.partial();
export type ActivityInput = z.infer<typeof createActivity>;
export type ActivityPatch = z.infer<typeof patchActivity>;

export interface Activity {
  id: string; taskId: string; title: string; estimatedMinutes: number;
  position: number; completedAt: string | null;
}

export interface ActivityRow {
  id: string; task_id: string; title: string; estimated_minutes: number;
  position: number; completed_at: string | null;
}
