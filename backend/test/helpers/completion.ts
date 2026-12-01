import type { CompleteResult } from '../../src/modules/activities/completion.schemas.js';
import { expectJson } from './http.js';
import { firstStep, type visionFixture } from './visions.js';

type Fixture = ReturnType<typeof visionFixture>;

export function complete(fixture: Fixture, activityId: string, user = fixture.owner) {
  return fixture.server.inject({ method: 'POST', url: `/activities/${activityId}/complete`, headers: user.headers });
}

export function completeResult(fixture: Fixture, activityId: string) {
  return expectJson<CompleteResult>(fixture.server, {
    method: 'POST', url: `/activities/${activityId}/complete`, headers: fixture.owner.headers,
  }, 200);
}

export async function singleActivityVision(fixture: Fixture) {
  const vision = await fixture.create();
  const { task, activity } = firstStep(vision);
  fixture.db.prepare(`DELETE FROM tasks WHERE mission_id IN (SELECT id FROM missions WHERE vision_id = ?)
    AND id <> ?`).run(vision.id, task.id);
  fixture.db.prepare('DELETE FROM activities WHERE task_id = ? AND id <> ?').run(task.id, activity.id);
  return { vision, task, activity };
}

export function completionSnapshot(fixture: Fixture) {
  return {
    activities: fixture.db.prepare('SELECT id, completed_at FROM activities ORDER BY id').all(),
    tasks: fixture.db.prepare('SELECT id, completed_at FROM tasks ORDER BY id').all(),
    visions: fixture.db.prepare('SELECT id, status, completed_at FROM visions ORDER BY id').all(),
    users: fixture.db.prepare(`SELECT id, xp, level, current_streak, longest_streak, last_active_date
      FROM users ORDER BY id`).all(),
  };
}
