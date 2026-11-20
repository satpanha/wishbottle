import { expect, test } from 'vitest';
import type { Activity } from '../src/modules/activities/activities.schemas.js';
import type { Mission, Task, Vision } from '../src/modules/visions/visions.schemas.js';
import { expectJson } from './helpers/http.js';
import { firstStep, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('edits every allowed vision field while preserving the saved plan', async () => {
  const vision = await fixture.create();
  const payload = { title: 'Updated vision', description: '', targetDate: '2027-01-20', bottleColor: '#4488CC', status: 'archived' };
  const response = await fixture.server.inject({ method: 'PATCH', url: `/visions/${vision.id}`, headers: fixture.owner.headers, payload });
  expect(response.statusCode).toBe(200);
  expect(response.json()).toEqual({
    ...vision, title: payload.title, description: '', targetDate: payload.targetDate,
    status: 'archived', bottle: { ...vision.bottle, color: payload.bottleColor }
  });
  expect((await fixture.fetch(vision.id)).json()).toEqual(response.json());
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(1);
});

test('edits a mission, task, and activity and persists each nested response', async () => {
  const vision = await fixture.create();
  const { mission, task, activity } = firstStep(vision);
  const updatedMission = await expectJson<Mission>(fixture.server, {
    method: 'PATCH', url: `/missions/${mission.id}`, headers: fixture.owner.headers,
    payload: { title: 'A new phase', description: 'New mission description' }
  }, 200);
  expect(updatedMission).toEqual({ ...mission, title: 'A new phase', description: 'New mission description' });
  const updatedTask = await expectJson<Task>(fixture.server, {
    method: 'PATCH', url: `/tasks/${task.id}`, headers: fixture.owner.headers,
    payload: { title: 'A new day', description: '', dueDate: '2026-11-19' }
  }, 200);
  expect(updatedTask).toEqual({ ...task, title: 'A new day', description: '', dueDate: '2026-11-19' });
  const updatedActivity = await expectJson<Activity>(fixture.server, {
    method: 'PATCH', url: `/activities/${activity.id}`, headers: fixture.owner.headers,
    payload: { title: 'A smaller action', estimatedMinutes: 5 }
  }, 200);
  expect(updatedActivity).toEqual({ ...activity, title: 'A smaller action', estimatedMinutes: 5 });
  const updated = (await fixture.fetch(vision.id)).json<Vision>();
  expect(updated.missions[0].title).toBe('A new phase');
  expect(updated.missions[0].tasks[0].title).toBe('A new day');
  expect(updated.missions[0].tasks[0].activities[0]).toEqual(updatedActivity);
  expect(updated.overdueTaskCount).toBe(1);
});

async function addEmptyTask(missionId: string) {
  return expectJson<Task>(fixture.server, { method: 'POST', url: `/missions/${missionId}/tasks`,
    headers: fixture.owner.headers, payload: { title: 'An extra small step', dueDate: '2026-11-21' } }, 201);
}

test('creates tasks with defaults, parent references, and append positions', async () => {
  const vision = await fixture.create();
  const mission = vision.missions[0];
  const task = await addEmptyTask(mission.id);
  expect(task).toEqual({
    id: expect.any(String), missionId: mission.id, title: 'An extra small step', description: '',
    dueDate: '2026-11-21', position: 3, completedAt: null, activities: []
  });
  expect((await fixture.fetch(vision.id)).json<Vision>().bottle.capacity).toBe(12);
});

test('creates activities with defaults, parent references, and append positions', async () => {
  const vision = await fixture.create();
  const task = await addEmptyTask(vision.missions[0].id);
  const firstActivity = await expectJson<Activity>(fixture.server, {
    method: 'POST', url: `/tasks/${task.id}/activities`, headers: fixture.owner.headers,
    payload: { title: 'Try a first action' }
  }, 201);
  expect(firstActivity).toEqual({
    id: expect.any(String), taskId: task.id, title: 'Try a first action',
    estimatedMinutes: 10, position: 0, completedAt: null
  });
  const next = await expectJson<Activity>(fixture.server, {
    method: 'POST', url: `/tasks/${task.id}/activities`, headers: fixture.owner.headers,
    payload: { title: 'Another action', estimatedMinutes: 30 }
  }, 201);
  expect(next).toMatchObject({ estimatedMinutes: 30, position: 1 });
  const updated = (await fixture.fetch(vision.id)).json<Vision>();
  expect(updated.bottle.capacity).toBe(14);
  expect(updated.missions[0].tasks[3].activities).toEqual([firstActivity, next]);
});

test.each(['visions', 'missions', 'tasks', 'activities'] as const)(
  'deletes %s with 204 and cascades through descendants', async (entity) => {
    const vision = await fixture.create();
    const mission = vision.missions[0];
    const task = mission.tasks[0];
    const ids = { visions: vision.id, missions: mission.id, tasks: task.id, activities: task.activities[0].id };
    const response = await fixture.server.inject({ method: 'DELETE', url: `/${entity}/${ids[entity]}`, headers: fixture.owner.headers });
    expect(response.statusCode).toBe(204);
    expect(response.body).toBe('');
    const expectedActivities = { visions: 0, missions: 6, tasks: 10, activities: 11 };
    expect(fixture.count('activities')).toBe(expectedActivities[entity]);
    if (entity === 'visions') {
      expect(fixture.count('visions')).toBe(0);
      expect(fixture.count('missions')).toBe(0);
      expect(fixture.count('tasks')).toBe(0);
      expect((await fixture.fetch(vision.id)).statusCode).toBe(404);
    } else {
      expect((await fixture.fetch(vision.id)).json().bottle.capacity).toBe(expectedActivities[entity]);
    }
    const missing = await fixture.server.inject({ method: 'DELETE', url: `/${entity}/${ids[entity]}`, headers: fixture.owner.headers });
    expect(missing.statusCode).toBe(404);
  },
);
