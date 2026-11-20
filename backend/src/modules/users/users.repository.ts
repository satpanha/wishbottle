import type Database from 'better-sqlite3';
import type { ProfileInput } from './users.schemas.js';

export interface UserRow {
  id: string; email: string; password_hash: string; name: string; timezone: string;
  xp: number; level: number; current_streak: number; longest_streak: number;
  last_active_date: string | null; created_at: string;
}

interface NewUser {
  id: string; email: string; passwordHash: string; name: string; createdAt: string;
}

export class UsersRepository {
  constructor(private readonly db: Database.Database) { }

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

  update(id: string, input: ProfileInput) {
    this.db.prepare('UPDATE users SET name = COALESCE(?, name), timezone = COALESCE(?, timezone) WHERE id = ?')
      .run(input.name ?? null, input.timezone ?? null, id);
  }
}
