import { DEFAULTS } from '../../shared/constants.js';
import type { UserRow } from './users.repository.js';
import type { User } from './users.schemas.js';

export function toUser(row: UserRow): User {
  return {
    id: row.id, email: row.email, name: row.name, timezone: row.timezone,
    xp: row.xp, level: row.level, xpIntoLevel: row.xp % DEFAULTS.xpForNextLevel,
    xpForNextLevel: DEFAULTS.xpForNextLevel, currentStreak: row.current_streak,
    longestStreak: row.longest_streak, lastActiveDate: row.last_active_date, badges: [],
  };
}
