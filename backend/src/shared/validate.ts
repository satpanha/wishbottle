import { z } from 'zod';
import { LIMITS } from './constants.js';

export const title = z.string().trim().min(1).max(LIMITS.title);
export const description = z.string().max(LIMITS.description);
export const dateOnly = z.string().regex(/^\d{4}-\d{2}-\d{2}$/).refine((value) => {
  const parsed = new Date(`${value}T00:00:00.000Z`);
  return Number.isFinite(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value;
}, 'Use a real calendar date in YYYY-MM-DD format.');
export const idParams = z.object({ id: z.string().uuid() }).strict();
export const emptyBody = z.object({}).strict();
export const emptyQuery = emptyBody;
export const timezone = z.string().refine((value) => {
  try {
    new Intl.DateTimeFormat('en-US', { timeZone: value });
    return true;
  } catch { return false; }
}, 'Use a valid timezone, such as Asia/Phnom_Penh.');
