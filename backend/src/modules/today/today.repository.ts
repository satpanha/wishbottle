import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../../common/tokens.js';
import type Database from 'better-sqlite3';
import type { TodayRow } from './today.schemas.js';

@Injectable()
export class TodayRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  incomplete(userId: string, today: string) {
    return this.db.prepare(`SELECT a.*, t.title AS task_title, v.id AS vision_id,
      v.title AS vision_title, v.bottle_color FROM activities a JOIN tasks t ON t.id = a.task_id
      JOIN missions m ON m.id = t.mission_id JOIN visions v ON v.id = m.vision_id
      WHERE v.user_id = ? AND v.status = 'active' AND t.due_date <= ? AND a.completed_at IS NULL
      ORDER BY t.due_date, v.created_at, v.id, m.position, m.id, t.position, t.id, a.position, a.id`)
      .all(userId, today) as TodayRow[];
  }

  completed(userId: string) {
    return this.db.prepare(`SELECT a.completed_at FROM activities a JOIN tasks t ON t.id = a.task_id
      JOIN missions m ON m.id = t.mission_id JOIN visions v ON v.id = m.vision_id
      WHERE v.user_id = ? AND v.status = 'active' AND a.completed_at IS NOT NULL`)
      .all(userId) as Array<{ completed_at: string; }>;
  }
}
