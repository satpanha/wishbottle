import { randomUUID } from 'node:crypto';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterEach, beforeEach, expect, test } from 'vitest';
import { openDatabase } from '../src/db.js';
import { countRows, deleteRow } from './helpers/database.js';

let db: ReturnType<typeof openDatabase>;

beforeEach(() => { db = openDatabase(':memory:'); });
afterEach(() => { db.close(); });

test('creates all seven tables and enables foreign keys', () => {
  expect(db.prepare("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name").all())
    .toEqual(['activities', 'badges', 'missions', 'reflections', 'tasks', 'users', 'visions']
      .map((name) => ({ name })));
  expect(db.pragma('foreign_keys', { simple: true })).toBe(1);
  expect(() => db.prepare('INSERT INTO badges VALUES (?, ?, ?)')
    .run(randomUUID(), 'first_ball', new Date().toISOString())).toThrow(/FOREIGN KEY/);
});

test('persists users and safely runs the schema on reopen', () => {
  const directory = mkdtempSync(join(tmpdir(), 'wishbottle-db-test-'));
  let fileDb: ReturnType<typeof openDatabase> | undefined;

  try {
    fileDb = openDatabase(join(directory, 'test.db'));
    const id = randomUUID();
    fileDb.prepare(`
      INSERT INTO users (id, email, password_hash, name, created_at) VALUES (?, ?, ?, ?, ?)
    `).run(id, 'saved@example.com', 'hash', 'Saved', new Date().toISOString());
    fileDb.close();
    fileDb = openDatabase(join(directory, 'test.db'));
    expect(fileDb.prepare('SELECT id, timezone, xp, level FROM users').get()).toEqual({
      id, timezone: 'Asia/Phnom_Penh', xp: 0, level: 1,
    });
  } finally {
    if (fileDb?.open) fileDb.close();
    rmSync(directory, { recursive: true, force: true });
  }
});

function insertHierarchy() {
  const ids = {
    users: randomUUID(), visions: randomUUID(), missions: randomUUID(),
    tasks: randomUUID(), activities: randomUUID(),
  };
  const timestamp = new Date().toISOString();
  db.prepare('INSERT INTO users (id, email, password_hash, name, created_at) VALUES (?, ?, ?, ?, ?)')
    .run(ids.users, 'alex@example.com', 'hash', 'Alex', timestamp);
  db.prepare(`INSERT INTO visions
    (id, user_id, title, description, target_date, status, feasibility_score,
     feasibility_note, bottle_color, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
    .run(ids.visions, ids.users, 'Vision', '', '2026-12-31', 'active', 80, 'A kind note', 'blue', timestamp);
  db.prepare('INSERT INTO missions VALUES (?, ?, ?, ?, ?, ?, ?)')
    .run(ids.missions, ids.visions, 'Mission', '', 0, '2026-11-20', '2026-12-31');
  db.prepare('INSERT INTO tasks VALUES (?, ?, ?, ?, ?, ?, ?)')
    .run(ids.tasks, ids.missions, 'Task', '', 0, '2026-11-20', null);
  db.prepare('INSERT INTO activities VALUES (?, ?, ?, ?, ?, ?)')
    .run(ids.activities, ids.tasks, 'Activity', 10, 0, null);
  db.prepare('INSERT INTO reflections VALUES (?, ?, ?, ?, ?)')
    .run(randomUUID(), ids.users, ids.activities, 'A reflection', timestamp);
  db.prepare('INSERT INTO badges VALUES (?, ?, ?)').run(ids.users, 'first_ball', timestamp);
  return ids;
}

test.each(['users', 'visions', 'missions', 'tasks', 'activities'] as const)(
  'deleting %s cascades through descendants and reflections', (parent) => {
    const ids = insertHierarchy();
    deleteRow(db, parent, ids[parent]);

    const hierarchy = ['users', 'visions', 'missions', 'tasks', 'activities'] as const;
    for (const [position, table] of hierarchy.entries()) {
      expect(countRows(db, table)).toBe(position < hierarchy.indexOf(parent) ? 1 : 0);
    }
    expect(db.prepare('SELECT COUNT(*) AS count FROM reflections').get()).toEqual({ count: 0 });
    expect(db.prepare('SELECT COUNT(*) AS count FROM badges').get()).toEqual({
      count: parent === 'users' ? 0 : 1,
    });
  },
);

test('each badge code can be stored only once per user', () => {
  const ids = insertHierarchy();
  expect(() => db.prepare('INSERT INTO badges VALUES (?, ?, ?)')
    .run(ids.users, 'first_ball', new Date().toISOString())).toThrow(/UNIQUE/);
});
