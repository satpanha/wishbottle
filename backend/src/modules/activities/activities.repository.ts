import type { TransactionRunner } from '../../database/transaction-runner.js';
import { Inject, Injectable } from '@nestjs/common';
import { DATABASE, TRANSACTION_RUNNER } from '../../common/tokens.js';
import type Database from 'better-sqlite3';
import { PlanRepository } from '../visions/plan.repository.js';
import type { ActivityPatch, ActivityRow } from './activities.schemas.js';

@Injectable()
export class ActivitiesRepository {
  constructor(
    @Inject(TRANSACTION_RUNNER) private readonly transactions: TransactionRunner,@Inject(DATABASE) private readonly db: Database.Database,
    @Inject(PlanRepository) private readonly plan: PlanRepository) { }

  listForVision(visionId: string) {
    return this.db.prepare(`SELECT a.* FROM activities a JOIN tasks t ON t.id = a.task_id
      JOIN missions m ON m.id = t.mission_id WHERE m.vision_id = ? ORDER BY a.position, a.id`)
      .all(visionId) as ActivityRow[];
  }

  find(id: string) {
    return this.db.prepare('SELECT * FROM activities WHERE id = ?').get(id) as ActivityRow;
  }

  nextPosition(taskId: string) {
    const row = this.db.prepare('SELECT COALESCE(MAX(position), -1) + 1 AS position FROM activities WHERE task_id = ?')
      .get(taskId) as { position: number; };
    return row.position;
  }

  insert(row: ActivityRow) {
    this.db.prepare('INSERT INTO activities (id, task_id, title, estimated_minutes, position, completed_at) VALUES (?, ?, ?, ?, ?, ?)')
      .run(row.id, row.task_id, row.title, row.estimated_minutes, row.position, row.completed_at);
  }

  create(row: ActivityRow) {
    this.transactions.run(() => { this.insert(row); this.plan.reopenTask(row.task_id); });
  }

  update(id: string, input: ActivityPatch) {
    this.db.prepare('UPDATE activities SET title = COALESCE(?, title), estimated_minutes = COALESCE(?, estimated_minutes) WHERE id = ?')
      .run(input.title ?? null, input.estimatedMinutes ?? null, id);
  }

  remove(id: string) { this.db.prepare('DELETE FROM activities WHERE id = ?').run(id); }
}
