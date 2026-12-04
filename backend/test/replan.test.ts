import { expect, test, vi } from 'vitest';
import { completeResult } from './helpers/completion.js';
import { progressSnapshot, replan } from './helpers/replan.js';
import { firstStep, now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('keeps completed tasks, activities, and reflections; replaces unfinished work with future dates', async () => {
  const vision = await fixture.create();
  const { task } = firstStep(vision);
  for (const activity of task.activities) await completeResult(fixture, activity.id);
  await fixture.server.inject({ method: 'POST', url: `/activities/${task.activities[0].id}/reflection`,
    headers: fixture.owner.headers, payload: { text: 'I showed up.' } });
  const before = progressSnapshot(fixture);
  vi.setSystemTime(new Date('2026-11-25T12:00:00Z'));
  const result = await replan(fixture, vision.id);
  const tasks = result.missions.flatMap((mission) => mission.tasks);
  expect(tasks.find((item) => item.id === task.id)).toEqual({ ...task, completedAt: now,
    activities: task.activities.map((activity) => ({ ...activity, completedAt: now })) });
  expect(tasks.filter((item) => item.id !== task.id).every((item) => item.dueDate >= '2026-11-25')).toBe(true);
  expect(tasks.filter((item) => item.id !== task.id)).toHaveLength(6);
  expect(progressSnapshot(fixture)).toEqual(before);
  expect(fixture.db.prepare('SELECT text FROM reflections').all()).toEqual([{ text: 'I showed up.' }]);
  expect(fixture.planner.generatePlan.mock.calls.at(-1)?.[0].completedSummary).toEqual(task.activities.map((activity) => activity.title));
});

test('keeps completed activities, replaces incomplete work, and recomputes a partially completed task', async () => {
  const vision = await fixture.create();
  const { task, activity } = firstStep(vision);
  await completeResult(fixture, activity.id);
  vi.setSystemTime(new Date('2026-11-25T12:00:00Z'));
  const before = progressSnapshot(fixture);
  const result = await replan(fixture, vision.id);
  const kept = result.missions.flatMap((mission) => mission.tasks).find((item) => item.id === task.id);
  expect(kept).toEqual({ ...task, completedAt: '2026-11-25T12:00:00.000Z', activities: [{ ...activity, completedAt: now }] });
  expect(result.bottle).toMatchObject({ balls: 1, capacity: 13, isFull: false });
  expect(progressSnapshot(fixture)).toEqual(before);
});

test.each([['2026-11-19', '2026-11-27'], ['2026-11-22', '2026-11-27'], ['2026-11-23', '2026-11-23']])
  ('applies the less-than-three-days boundary for target %s', async (target, expected) => {
    const vision = await fixture.create();
    fixture.db.prepare('UPDATE visions SET target_date = ? WHERE id = ?').run(target, vision.id);
    const result = await replan(fixture, vision.id);
    expect(result.targetDate).toBe(expected);
    expect(fixture.planner.generatePlan.mock.calls.at(-1)?.[0].targetDate).toBe(expected);
    const end = result.feasibility.suggestedTargetDate ?? result.targetDate;
    expect(result.missions.every((mission) => mission.startDate >= '2026-11-20' && mission.endDate <= end)).toBe(true);
  });

test('recomputes a full vision without awarding progress or calling the planner for no remaining work', async () => {
  const vision = await fixture.create();
  fixture.db.prepare('UPDATE activities SET completed_at = ?').run(now);
  const before = progressSnapshot(fixture);
  const result = await replan(fixture, vision.id);
  expect(result.status).toBe('completed');
  expect(result.missions.flatMap((mission) => mission.tasks).every((task) => task.completedAt === now)).toBe(true);
  expect(fixture.db.prepare('SELECT completed_at FROM visions WHERE id = ?').get(vision.id)).toEqual({ completed_at: now });
  expect(fixture.planner.generatePlan).toHaveBeenCalledTimes(1);
  expect(progressSnapshot(fixture)).toEqual(before);
});

test('never reopens an already completed vision or repeats its full-bottle bonus', async () => {
  const vision = await fixture.create();
  const { activity } = firstStep(vision);
  fixture.db.prepare("UPDATE visions SET status = 'completed', completed_at = ? WHERE id = ?").run(now, vision.id);
  const result = await replan(fixture, vision.id);
  expect(result.status).toBe('completed');
  expect(result.bottle.isFull).toBe(false);
  expect(fixture.db.prepare('SELECT completed_at FROM visions WHERE id = ?').get(vision.id)).toEqual({ completed_at: now });
  expect(result.missions.flatMap((mission) => mission.tasks).flatMap((task) => task.activities).some((item) => item.id === activity.id))
    .toBe(false);
});

