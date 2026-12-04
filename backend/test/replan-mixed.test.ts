import { expect, test, vi } from 'vitest';
import { completeResult } from './helpers/completion.js';
import { progressSnapshot, replan } from './helpers/replan.js';
import { now, visionFixture } from './helpers/visions.js';

const fixture = visionFixture();

test('keeps fully completed tasks, retains completed activities in partial tasks, and replaces untouched work', async () => {
  const vision = await fixture.create();
  const [done, partial, untouched] = vision.missions[0].tasks;
  for (const activity of done.activities) await completeResult(fixture, activity.id);
  await completeResult(fixture, partial.activities[0].id);
  const before = progressSnapshot(fixture);
  vi.setSystemTime(new Date('2026-11-25T12:00:00.000Z'));
  const result = await replan(fixture, vision.id);
  const tasks = result.missions.flatMap((mission) => mission.tasks);
  expect(tasks.find((task) => task.id === done.id)).toEqual({ ...done, completedAt: now,
    activities: done.activities.map((activity) => ({ ...activity, completedAt: now })) });
  expect(tasks.find((task) => task.id === partial.id)).toEqual({ ...partial, completedAt: '2026-11-25T12:00:00.000Z',
    activities: [{ ...partial.activities[0], completedAt: now }] });
  expect(tasks.some((task) => task.id === untouched.id)).toBe(false);
  const replacements = tasks.filter((task) => ![done.id, partial.id].includes(task.id));
  expect(replacements).toHaveLength(6);
  expect(replacements.every((task) => task.dueDate >= '2026-11-25' && task.completedAt === null)).toBe(true);
  expect(result.missions.some((mission) => mission.id === vision.missions[1].id)).toBe(false);
  expect(result.bottle).toMatchObject({ balls: 3, capacity: 15, isFull: false });
  expect(progressSnapshot(fixture)).toEqual(before);
});
