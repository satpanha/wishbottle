import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../../common/tokens.js';
import type Database from 'better-sqlite3';
import type { Counts } from '../game/game.rules.js';
import type { CompletionContext } from './completion.schemas.js';

@Injectable()
export class CompletionRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  context(activityId: string) {
    return this.db.prepare(`SELECT a.task_id, m.vision_id, v.completed_at AS vision_completed_at
      FROM activities a JOIN tasks t ON t.id = a.task_id JOIN missions m ON m.id = t.mission_id
      JOIN visions v ON v.id = m.vision_id WHERE a.id = ?`).get(activityId) as CompletionContext;
  }

  taskCounts(taskId: string) {
    return this.db.prepare('SELECT COUNT(*) AS capacity, COUNT(completed_at) AS balls FROM activities WHERE task_id = ?')
      .get(taskId) as Counts;
  }

  completeActivity(id: string, at: string) {
    this.db.prepare('UPDATE activities SET completed_at = ? WHERE id = ?').run(at, id);
  }

  completeTask(id: string, at: string) {
    this.db.prepare('UPDATE tasks SET completed_at = ? WHERE id = ?').run(at, id);
  }

  completeVision(id: string, at: string) {
    this.db.prepare("UPDATE visions SET status = 'completed', completed_at = ? WHERE id = ?").run(at, id);
  }

  insertReflection(id: string, userId: string, activityId: string, text: string, at: string) {
    this.db.prepare('INSERT INTO reflections (id, user_id, activity_id, text, created_at) VALUES (?, ?, ?, ?, ?)')
      .run(id, userId, activityId, text, at);
  }
}
