import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../common/tokens.js';
import type Database from 'better-sqlite3';

const queries = {
  visions: 'SELECT id FROM visions WHERE id = ? AND user_id = ?',
  missions: `SELECT m.id FROM missions m JOIN visions v ON v.id = m.vision_id
    WHERE m.id = ? AND v.user_id = ?`,
  tasks: `SELECT t.id FROM tasks t JOIN missions m ON m.id = t.mission_id
    JOIN visions v ON v.id = m.vision_id WHERE t.id = ? AND v.user_id = ?`,
  activities: `SELECT a.id FROM activities a JOIN tasks t ON t.id = a.task_id
    JOIN missions m ON m.id = t.mission_id JOIN visions v ON v.id = m.vision_id
    WHERE a.id = ? AND v.user_id = ?`,
} as const;

export type OwnedEntity = keyof typeof queries;

@Injectable()
export class OwnershipRepository {
  constructor(@Inject(DATABASE) private readonly db: Database.Database) { }

  exists(entity: OwnedEntity, userId: string, id: string) {
    return this.db.prepare(queries[entity]).get(id, userId) !== undefined;
  }
}
