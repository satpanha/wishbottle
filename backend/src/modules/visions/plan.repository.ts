import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../../common/tokens.js';
import type Database from 'better-sqlite3';
import type { MissionRow, TaskRow } from './visions.rows.js';
import type { MissionPatch, TaskPatch } from './visions.schemas.js';

@Injectable()
export class PlanRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  missionsForVision(visionId: string) {
    return this.db.prepare('SELECT * FROM missions WHERE vision_id = ? ORDER BY position, id')
      .all(visionId) as MissionRow[];
  }

  tasksForVision(visionId: string) {
    return this.db.prepare(`SELECT t.* FROM tasks t JOIN missions m ON m.id = t.mission_id
      WHERE m.vision_id = ? ORDER BY t.position, t.id`).all(visionId) as TaskRow[];
  }

  findMission(id: string) {
    return this.db.prepare('SELECT * FROM missions WHERE id = ?').get(id) as MissionRow;
  }

  findTask(id: string) {
    return this.db.prepare('SELECT * FROM tasks WHERE id = ?').get(id) as TaskRow;
  }

  insertMission(row: MissionRow) {
    this.db.prepare('INSERT INTO missions (id, vision_id, title, description, position, start_date, end_date) VALUES (?, ?, ?, ?, ?, ?, ?)')
      .run(row.id, row.vision_id, row.title, row.description, row.position, row.start_date, row.end_date);
  }

  insertTask(row: TaskRow) {
    this.db.prepare('INSERT INTO tasks (id, mission_id, title, description, position, due_date, completed_at) VALUES (?, ?, ?, ?, ?, ?, ?)')
      .run(row.id, row.mission_id, row.title, row.description, row.position, row.due_date, row.completed_at);
  }

  nextTaskPosition(missionId: string) {
    const row = this.db.prepare('SELECT COALESCE(MAX(position), -1) + 1 AS position FROM tasks WHERE mission_id = ?')
      .get(missionId) as { position: number; };
    return row.position;
  }

  updateMission(id: string, input: MissionPatch) {
    this.db.prepare('UPDATE missions SET title = COALESCE(?, title), description = COALESCE(?, description) WHERE id = ?')
      .run(input.title ?? null, input.description ?? null, id);
  }

  updateTask(id: string, input: TaskPatch) {
    this.db.prepare('UPDATE tasks SET title = COALESCE(?, title), description = COALESCE(?, description), due_date = COALESCE(?, due_date) WHERE id = ?')
      .run(input.title ?? null, input.description ?? null, input.dueDate ?? null, id);
  }

  reopenTask(id: string) { this.db.prepare('UPDATE tasks SET completed_at = NULL WHERE id = ?').run(id); }
  removeMission(id: string) { this.db.prepare('DELETE FROM missions WHERE id = ?').run(id); }
  removeTask(id: string) { this.db.prepare('DELETE FROM tasks WHERE id = ?').run(id); }
}
