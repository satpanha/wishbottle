import type { Activity, ActivityRow } from './activities.schemas.js';

export function toActivity(row: ActivityRow): Activity {
  return {
    id: row.id, taskId: row.task_id, title: row.title, estimatedMinutes: row.estimated_minutes,
    position: row.position, completedAt: row.completed_at
  };
}
