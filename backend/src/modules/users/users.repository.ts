import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../../common/tokens.js';
import type Database from 'better-sqlite3';
import type { GameProgress } from '../game/game.rules.js';
import type { ProfileInput } from './users.schemas.js';

export interface UserRow {
  id: string; email: string; password_hash: string; name: string; timezone: string;
  xp: number; level: number; current_streak: number; longest_streak: number;
  last_active_date: string | null; created_at: string;
}

interface NewUser {
  id: string; email: string; passwordHash: string; name: string; createdAt: string;
}

@Injectable()
export class UsersRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  findById(id: string) {
    return this.db.prepare('SELECT * FROM users WHERE id = ?').get(id) as UserRow | undefined;
  }

  findByEmail(email: string) {
    return this.db.prepare('SELECT * FROM users WHERE email = ?').get(email) as UserRow | undefined;
  }

  insert(user: NewUser) {
    return this.db.prepare(`INSERT INTO users (id, email, password_hash, name, created_at)
      VALUES (?, ?, ?, ?, ?) ON CONFLICT(email) DO NOTHING`)
      .run(user.id, user.email, user.passwordHash, user.name, user.createdAt).changes > 0;
  }

  updateProgress(id: string, progress: GameProgress) {
    this.db.prepare(`UPDATE users SET xp = ?, level = ?, current_streak = ?, longest_streak = ?, last_active_date = ?
      WHERE id = ?`).run(progress.xp, progress.level, progress.currentStreak,
        progress.longestStreak, progress.lastActiveDate, id);
  }

  update(id: string, input: ProfileInput) {
    this.db.prepare('UPDATE users SET name = COALESCE(?, name), timezone = COALESCE(?, timezone) WHERE id = ?')
      .run(input.name ?? null, input.timezone ?? null, id);
  }
}
