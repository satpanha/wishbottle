import { z } from 'zod';
import { title, timezone } from '../../shared/validate.js';

export const profileBody = z.object({ name: title.optional(), timezone: timezone.optional() }).strict();
export type ProfileInput = z.infer<typeof profileBody>;

export interface User {
  id: string; email: string; name: string; timezone: string;
  xp: number; level: number; xpIntoLevel: number; xpForNextLevel: number;
  currentStreak: number; longestStreak: number; lastActiveDate: string | null;
  badges: Array<{ code: string; title: string; earnedAt: string; }>;
}
