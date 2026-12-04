import { Inject, Injectable } from '@nestjs/common';
import { AI_PLANNER, CLOCK, ID_GENERATOR, TRANSACTION_RUNNER } from '../../common/tokens.js';
import type { TransactionRunner } from '../../database/transaction-runner.js';
import { PLANNING } from '../../shared/constants.js';
import { addDays, daysBetween, todayInTimezone, type Clock } from '../../shared/dates.js';
import { AppError } from '../../shared/errors.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import { isComplete } from '../game/game.rules.js';
import { taskCompletionDate } from '../game/plan-edit.rules.js';
import type { AiPlanner, Plan, PlanInput } from '../planner/ai-planner.js';
import { budgetPlanInput } from '../planner/planner-input.js';
import { validatePlan } from '../planner/planner.schemas.js';
import { UsersService } from '../users/users.service.js';
import { preparePlan } from './plan.prepare.js';
import { replanFingerprint } from './replan.fingerprint.js';
import { ReplanRepository } from './replan.repository.js';
import { VisionsRepository } from './visions.repository.js';
import { VisionsService } from './visions.service.js';

@Injectable()
export class ReplanService {
  private readonly running = new Set<string>();

  constructor(
    private readonly repository: ReplanRepository,
    private readonly visions: VisionsRepository,
    private readonly view: VisionsService,
    private readonly users: UsersService,
    private readonly ownership: OwnershipService,
    @Inject(AI_PLANNER) private readonly planner: AiPlanner,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly id: () => string,
    @Inject(TRANSACTION_RUNNER) private readonly transactions: TransactionRunner,
  ) { }

  async replan(userId: string, visionId: string) {
    this.ownership.requireOwned('visions', userId, visionId);
    if (this.running.has(visionId)) throw this.conflict();
    this.running.add(visionId);
    try {
      const fingerprint = this.fingerprint(visionId);
      const input = this.input(userId, visionId);
      const counts = this.visions.counts(visionId);
      const plan = counts.capacity > counts.balls ? validatePlan(await this.planner.generatePlan(input), input) : null;
      this.transactions.run(() => {
        this.requireUnchanged(userId, visionId, input, fingerprint);
        this.save(userId, visionId, input, plan);
      });
      return this.view.get(userId, visionId);
    } finally {
      this.running.delete(visionId);
    }
  }

  private conflict() {
    return new AppError(409, 'REPLAN_CONFLICT', 'This vision is being replanned or has changed. Please try again.');
  }

  private fingerprint(visionId: string) {
    return replanFingerprint(this.visions.find(visionId), this.visions.planRows(visionId));
  }

  private requireUnchanged(userId: string, visionId: string, input: PlanInput, fingerprint: string) {
    const today = todayInTimezone(this.users.get(userId).timezone, this.clock());
    if (today !== input.today || this.fingerprint(visionId) !== fingerprint) throw this.conflict();
  }

  private input(userId: string, visionId: string): PlanInput {
    const vision = this.visions.find(visionId);
    const timezone = this.users.get(userId).timezone;
    const today = todayInTimezone(timezone, this.clock());
    const targetDate = daysBetween(today, vision.target_date) < PLANNING.minimumDays
      ? addDays(today, PLANNING.extendedDays) : vision.target_date;
    const completedSummary = this.visions.planRows(visionId).activities
      .filter((activity) => activity.completed_at !== null).map((activity) => activity.title);
    return budgetPlanInput({ title: vision.title, description: vision.description, today, targetDate, timezone, completedSummary });
  }

  private save(userId: string, visionId: string, input: PlanInput, plan: Plan | null) {
    this.ownership.requireOwned('visions', userId, visionId);
    this.repository.removeIncompleteWork(visionId);
    if (plan) {
      const rows = preparePlan(plan, visionId, this.id);
      const positions = this.visions.planRows(visionId).missions.map((mission) => mission.position);
      const offset = Math.max(-1, ...positions) + 1;
      rows.missions.forEach((mission) => { mission.position += offset; });
      this.visions.insertPlan(rows);
    }
    const vision = this.visions.find(visionId);
    const feasibility = plan?.feasibility ?? {
      score: vision.feasibility_score, note: vision.feasibility_note, suggestedTargetDate: vision.suggested_target_date,
    };
    this.repository.updatePlan(visionId, input.targetDate, feasibility);
    this.recompute(visionId);
  }

  private recompute(visionId: string) {
    const rows = this.visions.planRows(visionId);
    const at = this.clock().toISOString();
    for (const task of rows.tasks) {
      const activities = rows.activities.filter((activity) => activity.task_id === task.id);
      const counts = { capacity: activities.length, balls: activities.filter((activity) => activity.completed_at !== null).length };
      this.repository.setTaskCompletion(task.id, taskCompletionDate(counts, task.completed_at, at));
    }
    const vision = this.visions.find(visionId);
    if (isComplete(this.visions.counts(visionId)) || vision.completed_at !== null) {
      this.repository.markVisionCompleted(visionId, at);
    }
  }
}
