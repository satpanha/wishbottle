import type Database from 'better-sqlite3';
import type { ActivitiesRepository } from '../activities/activities.repository.js';
import type { PlanRepository } from './plan.repository.js';
import type { PlanRows, VisionRow } from './visions.rows.js';
import type { VisionPatch } from './visions.schemas.js';

export class VisionsRepository {
  constructor(
    private readonly db: Database.Database, private readonly plan: PlanRepository,
    private readonly activities: ActivitiesRepository,
  ) { }

  list(userId: string) {
    return this.db.prepare('SELECT * FROM visions WHERE user_id = ? ORDER BY created_at, id').all(userId) as VisionRow[];
  }

  find(id: string) { return this.db.prepare('SELECT * FROM visions WHERE id = ?').get(id) as VisionRow; }

  counts(id: string) {
    return this.db.prepare(`SELECT COUNT(a.id) AS capacity, COUNT(a.completed_at) AS balls
      FROM missions m JOIN tasks t ON t.mission_id = m.id JOIN activities a ON a.task_id = t.id
      WHERE m.vision_id = ?`).get(id) as { capacity: number; balls: number; };
  }

  overdue(id: string, today: string) {
    const row = this.db.prepare(`SELECT COUNT(*) AS count FROM tasks t JOIN missions m ON m.id = t.mission_id
      WHERE m.vision_id = ? AND t.due_date < ? AND EXISTS
      (SELECT 1 FROM activities a WHERE a.task_id = t.id AND a.completed_at IS NULL)`)
      .get(id, today) as { count: number; };
    return row.count;
  }

  planRows(id: string): PlanRows {
    return {
      missions: this.plan.missionsForVision(id), tasks: this.plan.tasksForVision(id),
      activities: this.activities.listForVision(id)
    };
  }

  create(row: VisionRow, rows: PlanRows) {
    this.db.transaction(() => {
      this.db.prepare(`INSERT INTO visions (id, user_id, title, description, target_date, status,
        feasibility_score, feasibility_note, suggested_target_date, bottle_color, completed_at, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
        .run(row.id, row.user_id, row.title, row.description, row.target_date, row.status, row.feasibility_score,
          row.feasibility_note, row.suggested_target_date, row.bottle_color, row.completed_at, row.created_at);
      rows.missions.forEach((mission) => this.plan.insertMission(mission));
      rows.tasks.forEach((task) => this.plan.insertTask(task));
      rows.activities.forEach((activity) => this.activities.insert(activity));
    })();
  }

  update(id: string, input: VisionPatch) {
    this.db.prepare(`UPDATE visions SET title = COALESCE(?, title), description = COALESCE(?, description),
      target_date = COALESCE(?, target_date), bottle_color = COALESCE(?, bottle_color), status = COALESCE(?, status)
      WHERE id = ?`).run(input.title ?? null, input.description ?? null, input.targetDate ?? null,
      input.bottleColor ?? null, input.status ?? null, id);
  }

  remove(id: string) { this.db.prepare('DELETE FROM visions WHERE id = ?').run(id); }
}
