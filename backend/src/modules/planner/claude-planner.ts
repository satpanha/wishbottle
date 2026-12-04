import { PLANNING } from '../../shared/constants.js';
import type { AiPlanner, Plan, PlanInput } from './ai-planner.js';
import { validatePlan } from './planner.schemas.js';

type PlanRequest = (input: PlanInput, signal: AbortSignal) => Promise<string>;

export class ClaudePlanner implements AiPlanner {
  constructor(private readonly request: PlanRequest, private readonly fallback: AiPlanner) { }

  async generatePlan(input: PlanInput): Promise<Plan> {
    const controller = new AbortController();
    let timer: ReturnType<typeof setTimeout> | undefined;
    const timeout = new Promise<Plan>((_resolve, reject) => {
      timer = setTimeout(() => { controller.abort(); reject(new Error('Planner timed out')); }, PLANNING.timeoutMs);
    });
    try {
      return await Promise.race([this.generateValidated(input, controller.signal), timeout]);
    } catch {
      return this.fallback.generatePlan(input);
    } finally {
      clearTimeout(timer);
    }
  }

  private async generateValidated(input: PlanInput, signal: AbortSignal): Promise<Plan> {
    for (let attempt = 0; attempt < PLANNING.attempts; attempt++) {
      const text = await this.request(input, signal);
      try { return validatePlan(JSON.parse(text) as unknown, input); }
      catch { if (signal.aborted) break; }
    }
    throw new Error('Planner returned an invalid plan');
  }
}
