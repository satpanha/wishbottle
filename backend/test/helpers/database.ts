import type Database from 'better-sqlite3';

const counts = {
  users: 'SELECT COUNT(*) AS count FROM users', visions: 'SELECT COUNT(*) AS count FROM visions',
  missions: 'SELECT COUNT(*) AS count FROM missions', tasks: 'SELECT COUNT(*) AS count FROM tasks',
  activities: 'SELECT COUNT(*) AS count FROM activities',
} as const;
const deletions = {
  users: 'DELETE FROM users WHERE id = ?', visions: 'DELETE FROM visions WHERE id = ?',
  missions: 'DELETE FROM missions WHERE id = ?', tasks: 'DELETE FROM tasks WHERE id = ?',
  activities: 'DELETE FROM activities WHERE id = ?',
} as const;

export function countRows(db: Database.Database, table: keyof typeof counts) {
  return (db.prepare(counts[table]).get() as { count: number; }).count;
}

export function deleteRow(db: Database.Database, table: keyof typeof deletions, id: string) {
  db.prepare(deletions[table]).run(id);
}
