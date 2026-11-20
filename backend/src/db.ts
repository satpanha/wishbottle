import { readFileSync } from 'node:fs';
import Database from 'better-sqlite3';

export function openDatabase(filename: string) {
  const db = new Database(filename);

  try {
    db.pragma('foreign_keys = ON');
    const schema = readFileSync(new URL('../schema.sql', import.meta.url), 'utf8');
    db.transaction(() => db.exec(schema))();
    return db;
  } catch (error) {
    db.close();
    throw error;
  }
}
