import { z } from 'zod';
import { LIMITS } from '../../shared/constants.js';
import { emptyBody } from '../../shared/validate.js';
import type { Activity } from './activities.schemas.js';

export const completionBody = emptyBody;
export const reflectionBody = z.object({ text: z.string().min(1).max(LIMITS.reflection) }).strict();

export interface CompletionContext {
  task_id: string; vision_id: string; vision_completed_at: string | null;
}
export interface CompleteResult {
  activity: Activity;
  xpGained: number;
  user: { xp: number; level: number; leveledUp: boolean; currentStreak: number; longestStreak: number; };
  bottle: { visionId: string; balls: number; capacity: number; isFull: boolean; justFilled: boolean; };
  taskCompleted: boolean;
  newBadges: Array<{ code: string; title: string; }>;
  encouragement: string;
  reflectionPrompt: string;
}
