import type { Plan } from '../planner/ai-planner.js';
import type { PlanRows } from './visions.rows.js';

type PlanTask = Plan['missions'][number]['tasks'][number];

function appendTask(rows: PlanRows, task: PlanTask, missionId: string, position: number, id: () => string) {
  const taskId = id();
  rows.tasks.push({
    id: taskId, mission_id: missionId, title: task.title, description: task.description,
    position, due_date: task.dueDate, completed_at: null
  });
  task.activities.forEach((activity, activityPosition) => rows.activities.push({
    id: id(), task_id: taskId, title: activity.title, estimated_minutes: activity.estimatedMinutes,
    position: activityPosition, completed_at: null,
  }));
}

export function preparePlan(plan: Plan, visionId: string, id: () => string): PlanRows {
  const rows: PlanRows = { missions: [], tasks: [], activities: [] };
  plan.missions.forEach((mission, position) => {
    const missionId = id();
    rows.missions.push({
      id: missionId, vision_id: visionId, title: mission.title, description: mission.description,
      position, start_date: mission.startDate, end_date: mission.endDate
    });
    mission.tasks.forEach((task, taskPosition) => appendTask(rows, task, missionId, taskPosition, id));
  });
  return rows;
}
