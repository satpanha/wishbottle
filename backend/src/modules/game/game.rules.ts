import { DEFAULTS, XP } from '../../shared/constants.js';
import { addDays, todayInTimezone } from '../../shared/dates.js';

export interface Counts { capacity: number; balls: number; }
export interface Streak {
  currentStreak: number; longestStreak: number; lastActiveDate: string | null;
}
export interface GameProgress extends Streak { xp: number; level: number; }

export function isComplete({ capacity, balls }: Counts) {
  return capacity > 0 && balls >= capacity;
}

export function bottleAfterCompletion(counts: Counts, firstFilledAt: string | null) {
  const after = { ...counts, balls: counts.balls + 1 };
  const isFull = isComplete(after);
  return { ...after, isFull, justFilled: isFull && !isComplete(counts) && firstFilledAt === null };
}

export function completionXp(taskCompleted: boolean, justFilled: boolean) {
  return XP.activity + (taskCompleted ? XP.task : 0) + (justFilled ? XP.bottle : 0);
}

export function levelForXp(xp: number) {
  return Math.floor(xp / DEFAULTS.xpForNextLevel) + 1;
}

export function streakAfterCompletion(previous: Streak, now: Date, timezone: string) {
  const today = todayInTimezone(timezone, now);
  if (previous.lastActiveDate === today) return {
    currentStreak: previous.currentStreak, longestStreak: previous.longestStreak, lastActiveDate: today,
  };
  const currentStreak = previous.lastActiveDate === addDays(today, -1) ? previous.currentStreak + 1 : 1;
  return { currentStreak, longestStreak: Math.max(previous.longestStreak, currentStreak), lastActiveDate: today };
}
