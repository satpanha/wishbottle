import { Inject, Injectable } from '@nestjs/common';
import type Database from 'better-sqlite3';
import { DATABASE } from '../../common/tokens.js';

@Injectable()
export class PlanProgressRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  setTaskCompletion(id: string, completedAt: string | null) {
    this.db.prepare('UPDATE tasks SET completed_at = ? WHERE id = ?').run(completedAt, id);
  }

  markVisionCompleted(id: string, at: string) {
    this.db.prepare("UPDATE visions SET status = 'completed', completed_at = COALESCE(completed_at, ?) WHERE id = ?")
      .run(at, id);
  }
}
