import { BADGES, BADGE_THRESHOLDS } from '../../shared/constants.js';

type BadgeCode = keyof typeof BADGES;

export function completionBadges(progress: { currentStreak: number; level: number; }, justFilled: boolean): BadgeCode[] {
  const codes: BadgeCode[] = ['first_ball'];
  if (progress.currentStreak >= BADGE_THRESHOLDS.streak3) codes.push('streak_3');
  if (progress.currentStreak >= BADGE_THRESHOLDS.streak7) codes.push('streak_7');
  if (justFilled) codes.push('bottle_full');
  if (progress.level >= BADGE_THRESHOLDS.level) codes.push('level_5');
  return codes;
}

export function reflectionBadges(count: number): BadgeCode[] {
  return count >= BADGE_THRESHOLDS.reflections ? ['reflector'] : [];
}
