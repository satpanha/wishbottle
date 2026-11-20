import { expect } from 'vitest';
import type { Activity } from '../../src/modules/activities/activities.schemas.js';
import type { Mission, Task, Vision } from '../../src/modules/visions/visions.schemas.js';
import { expectValidPlan } from './plan.js';
import { visionInput } from './visions.js';

function expectKeys(value: object, keys: string[]) { expect(Object.keys(value).sort()).toEqual(keys.sort()); }

function expectActivity(activity: Activity, taskId: string, position: number) {
  expectKeys(activity, ['id', 'taskId', 'title', 'estimatedMinutes', 'position', 'completedAt']);
  expect(activity).toMatchObject({ taskId, position, completedAt: null });
}

function expectTask(task: Task, missionId: string, position: number) {
  expectKeys(task, ['id', 'missionId', 'title', 'description', 'position', 'dueDate', 'completedAt', 'activities']);
  expect(task).toMatchObject({ missionId, position, completedAt: null });
  task.activities.forEach((activity, index) => expectActivity(activity, task.id, index));
}

function expectMission(mission: Mission, visionId: string, position: number) {
  expectKeys(mission, ['id', 'visionId', 'title', 'description', 'position', 'startDate', 'endDate', 'tasks']);
  expect(mission).toMatchObject({ visionId, position });
  mission.tasks.forEach((task, index) => expectTask(task, mission.id, index));
}

export function expectVisionContracts(vision: Vision) {
  expectKeys(vision, ['id', 'title', 'description', 'targetDate', 'status', 'feasibility', 'bottle', 'overdueTaskCount', 'createdAt', 'missions']);
  expectValidPlan(vision, { ...visionInput, today: '2026-11-20', timezone: 'Asia/Phnom_Penh' });
  vision.missions.forEach((mission, index) => expectMission(mission, vision.id, index));
  const tasks = vision.missions.flatMap((mission) => mission.tasks);
  const ids = [vision.id, ...vision.missions.map((mission) => mission.id), ...tasks.map((task) => task.id),
  ...tasks.flatMap((task) => task.activities.map((activity) => activity.id))];
  expect(new Set(ids).size).toBe(ids.length);
  ids.forEach((id) => expect(id).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/));
}
