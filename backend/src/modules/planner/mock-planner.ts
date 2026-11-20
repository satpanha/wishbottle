import { DEFAULTS, LIMITS } from '../../shared/constants.js';
import { addDays, daysBetween } from '../../shared/dates.js';
import { dateOnly } from '../../shared/validate.js';
import type { AiPlanner, Plan, PlanInput } from './ai-planner.js';
import { mockSteps } from './mock-steps.js';

function createTasks(input: PlanInput, end: string) {
  const span = daysBetween(input.today, end);
  return mockSteps.map(([title, first, second], index) => ({
    title, description: `A small step toward ${input.title}. Take it at your own pace.`,
    dueDate: addDays(input.today, Math.floor(index * span / (DEFAULTS.mockTaskCount - 1))),
    activities: [
      { title: `${first} Goal: ${input.title}`.slice(0, LIMITS.title), estimatedMinutes: DEFAULTS.estimatedMinutes },
      { title: second, estimatedMinutes: DEFAULTS.mockSecondMinutes },
    ],
  }));
}

function createMissions(tasks: ReturnType<typeof createTasks>, title: string) {
  return Array.from({ length: LIMITS.minMissions }, (_, index) => {
    const start = index * DEFAULTS.mockTasksPerMission;
    const missionTasks = tasks.slice(start, start + DEFAULTS.mockTasksPerMission);
    return {
      title: `${index === 0 ? 'Find your starting point' : 'Build a little confidence'}: ${title}`.slice(0, LIMITS.title),
      description: 'Three manageable steps, with space to learn along the way.',
      startDate: missionTasks[0].dueDate, endDate: missionTasks[missionTasks.length - 1].dueDate, tasks: missionTasks,
    };
  });
}

export class MockPlanner implements AiPlanner {
  async generatePlan(input: PlanInput): Promise<Plan> {
    dateOnly.parse(input.today);
    dateOnly.parse(input.targetDate);
    const minimumEnd = addDays(input.today, DEFAULTS.mockTaskCount - 1);
    const suggestedTargetDate = input.targetDate < minimumEnd ? minimumEnd : null;
    return {
      feasibility: {
        score: suggestedTargetDate ? DEFAULTS.mockSuggestedScore : DEFAULTS.mockScore,
        note: suggestedTargetDate
          ? 'A little more time gives these small steps room. You can adjust the plan to suit you.'
          : 'There is room for six small steps. You can adjust each one as you learn.',
        suggestedTargetDate,
      },
      missions: createMissions(createTasks(input, suggestedTargetDate ?? input.targetDate), input.title),
    };
  }
}
