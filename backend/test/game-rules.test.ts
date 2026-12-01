import { expect, test } from 'vitest';
import { bottleAfterCompletion, completionXp, isComplete, levelForXp,
  streakAfterCompletion } from '../src/modules/game/game.rules.js';

const previous = { currentStreak: 2, longestStreak: 5, lastActiveDate: '2026-11-19' };

test('game XP awards ten for an activity plus exactly the task and first-full bonuses', () => {
  expect(completionXp(false, false)).toBe(10);
  expect(completionXp(true, false)).toBe(30);
  expect(completionXp(false, true)).toBe(110);
  expect(completionXp(true, true)).toBe(130);
});

test('game levels advance precisely at multiples of one hundred XP', () => {
  expect([0, 99, 100, 199, 200].map(levelForXp)).toEqual([1, 1, 2, 2, 3]);
});

test('game task completion requires positive capacity and all activities completed', () => {
  expect(isComplete({ capacity: 0, balls: 0 })).toBe(false);
  expect(isComplete({ capacity: 2, balls: 1 })).toBe(false);
  expect(isComplete({ capacity: 2, balls: 2 })).toBe(true);
});

test('game bottle reports the first full transition without repeating its bonus', () => {
  expect(bottleAfterCompletion({ capacity: 2, balls: 0 }, null))
    .toEqual({ capacity: 2, balls: 1, isFull: false, justFilled: false });
  expect(bottleAfterCompletion({ capacity: 2, balls: 1 }, null))
    .toEqual({ capacity: 2, balls: 2, isFull: true, justFilled: true });
  expect(bottleAfterCompletion({ capacity: 2, balls: 1 }, '2026-11-18T12:00:00Z').justFilled).toBe(false);
  expect(bottleAfterCompletion({ capacity: 2, balls: 2 }, null).justFilled).toBe(false);
});

test('game streak keeps same-day progress and does not mutate its input', () => {
  const original = { ...previous, lastActiveDate: '2026-11-20' };
  expect(streakAfterCompletion(original, new Date('2026-11-20T12:00:00Z'), 'Asia/Phnom_Penh')).toEqual(original);
  expect(original).toEqual({ currentStreak: 2, longestStreak: 5, lastActiveDate: '2026-11-20' });
});

test('game streak increments the next local day and retains the longest streak', () => {
  expect(streakAfterCompletion(previous, new Date('2026-11-20T12:00:00Z'), 'Asia/Phnom_Penh'))
    .toEqual({ currentStreak: 3, longestStreak: 5, lastActiveDate: '2026-11-20' });
});

test('game streak resets after a gap or first completion while preserving the record', () => {
  expect(streakAfterCompletion(previous, new Date('2026-11-22T12:00:00Z'), 'Asia/Phnom_Penh'))
    .toEqual({ currentStreak: 1, longestStreak: 5, lastActiveDate: '2026-11-22' });
  expect(streakAfterCompletion({ currentStreak: 0, longestStreak: 0, lastActiveDate: null },
    new Date('2026-11-20T12:00:00Z'), 'Asia/Phnom_Penh'))
    .toEqual({ currentStreak: 1, longestStreak: 1, lastActiveDate: '2026-11-20' });
});

test('game streak compares calendar days through DST and year boundaries', () => {
  expect(streakAfterCompletion({ ...previous, lastActiveDate: '2026-10-31' },
    new Date('2026-11-02T04:30:00Z'), 'America/New_York'))
    .toEqual({ currentStreak: 3, longestStreak: 5, lastActiveDate: '2026-11-01' });
  expect(streakAfterCompletion({ ...previous, lastActiveDate: '2026-12-31' },
    new Date('2027-01-01T01:00:00Z'), 'Asia/Phnom_Penh').currentStreak).toBe(3);
});

test('game streak uses the supplied timezone rather than the UTC date', () => {
  const instant = new Date('2026-11-20T18:00:00Z');
  expect(streakAfterCompletion(previous, instant, 'Asia/Phnom_Penh').lastActiveDate).toBe('2026-11-21');
  expect(streakAfterCompletion(previous, instant, 'America/Los_Angeles').lastActiveDate).toBe('2026-11-20');
});
