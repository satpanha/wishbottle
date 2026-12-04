import { BADGES, DEFAULTS } from '../../shared/constants.js';
import type { BadgeRow, UserRow } from './users.repository.js';
import type { User } from './users.schemas.js';

export function toUser(row: UserRow & { badges?: BadgeRow[]; }): User {
  return {
    id: row.id, email: row.email, name: row.name, timezone: row.timezone,
    xp: row.xp, level: row.level, xpIntoLevel: row.xp % DEFAULTS.xpForNextLevel,
    xpForNextLevel: DEFAULTS.xpForNextLevel, currentStreak: row.current_streak,
    longestStreak: row.longest_streak, lastActiveDate: row.last_active_date, badges: (row.badges ?? []).map(toBadge),
  };
}

function toBadge(row: BadgeRow) {
  return { code: row.code, title: BADGES[row.code], earnedAt: row.earned_at };
}
