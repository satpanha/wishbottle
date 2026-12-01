import { toActivity } from '../activities/activities.mapper.js';
import type { ActivityRow } from '../activities/activities.schemas.js';
import { isComplete } from '../game/game.rules.js';
import type { MissionRow, PlanRows, TaskRow, VisionRow } from './visions.rows.js';
import type { Mission, Task, VisionSummary } from './visions.schemas.js';

export function toSummary(row: VisionRow, counts: { capacity: number; balls: number; }, overdue: number): VisionSummary {
  return {
    id: row.id, title: row.title, description: row.description, targetDate: row.target_date, status: row.status,
    feasibility: { score: row.feasibility_score, note: row.feasibility_note, suggestedTargetDate: row.suggested_target_date },
    bottle: { color: row.bottle_color, ...counts, isFull: isComplete(counts) },
    overdueTaskCount: overdue, createdAt: row.created_at,
  };
}

export function toTask(row: TaskRow, activities: ActivityRow[]): Task {
  return {
    id: row.id, missionId: row.mission_id, title: row.title, description: row.description,
    position: row.position, dueDate: row.due_date, completedAt: row.completed_at,
    activities: activities.filter((activity) => activity.task_id === row.id).map(toActivity)
  };
}

export function toMission(row: MissionRow, rows: Pick<PlanRows, 'tasks' | 'activities'>): Mission {
  return {
    id: row.id, visionId: row.vision_id, title: row.title, description: row.description,
    position: row.position, startDate: row.start_date, endDate: row.end_date,
    tasks: rows.tasks.filter((task) => task.mission_id === row.id).map((task) => toTask(task, rows.activities))
  };
}
