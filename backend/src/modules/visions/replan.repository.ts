import { Inject, Injectable } from '@nestjs/common';
import type Database from 'better-sqlite3';
import { DATABASE } from '../../common/tokens.js';
import type { Plan } from '../planner/ai-planner.js';

@Injectable()
export class ReplanRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  removeIncompleteWork(visionId: string) {
    this.db.prepare(`DELETE FROM activities WHERE completed_at IS NULL AND task_id IN
      (SELECT t.id FROM tasks t JOIN missions m ON m.id = t.mission_id WHERE m.vision_id = ?)`)
      .run(visionId);
    this.db.prepare(`DELETE FROM tasks WHERE mission_id IN (SELECT id FROM missions WHERE vision_id = ?)
      AND NOT EXISTS (SELECT 1 FROM activities a WHERE a.task_id = tasks.id)`).run(visionId);
    this.db.prepare(`DELETE FROM missions WHERE vision_id = ?
      AND NOT EXISTS (SELECT 1 FROM tasks t WHERE t.mission_id = missions.id)`).run(visionId);
  }

  updatePlan(id: string, targetDate: string, feasibility: Plan['feasibility']) {
    this.db.prepare(`UPDATE visions SET target_date = ?, feasibility_score = ?, feasibility_note = ?,
      suggested_target_date = ? WHERE id = ?`)
      .run(targetDate, feasibility.score, feasibility.note, feasibility.suggestedTargetDate, id);
  }

  setTaskCompletion(id: string, completedAt: string | null) {
    this.db.prepare('UPDATE tasks SET completed_at = ? WHERE id = ?').run(completedAt, id);
  }

  markVisionCompleted(id: string, at: string) {
    this.db.prepare("UPDATE visions SET status = 'completed', completed_at = COALESCE(completed_at, ?) WHERE id = ?")
      .run(at, id);
  }
}
