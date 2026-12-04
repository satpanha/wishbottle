import { LIMITS, PLANNING } from '../../shared/constants.js';
import type { PlanInput } from './ai-planner.js';

export function serializePlanInput(input: PlanInput) {
  return JSON.stringify({
    today: input.today, targetDate: input.targetDate, timezone: input.timezone,
    untrustedGoalData: { title: input.title, description: input.description, completedSummary: input.completedSummary },
  });
}

function completedSummary(titles: string[], kept: number, total: number) {
  const summary = titles.slice(0, kept);
  if (total > kept) summary.push(`and ${total - kept} more completed`);
  return summary;
}

export function budgetPlanInput(input: PlanInput): PlanInput {
  const titles = input.completedSummary ?? [];
  const base = {
    ...input, title: input.title.slice(0, LIMITS.title), description: input.description.slice(0, LIMITS.description),
    completedSummary: titles.length ? completedSummary([], 0, titles.length) : input.completedSummary,
  };
  while (serializePlanInput(base).length > PLANNING.userPromptCharacters && base.description.length) {
    base.description = base.description.slice(0, -1);
  }
  if (!titles.length) return base;
  const sample = titles.slice(0, PLANNING.completedTitles).map((title) => title.slice(0, LIMITS.title));
  for (let kept = sample.length; kept >= 0; kept--) {
    const summary = completedSummary(sample, kept, titles.length);
    const candidate = { ...base, completedSummary: summary };
    if (summary.length <= PLANNING.completedTitles && serializePlanInput(candidate).length <= PLANNING.userPromptCharacters) {
      return candidate;
    }
  }
  return base;
}
