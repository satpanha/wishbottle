import { Inject, Injectable } from '@nestjs/common';
import { AI_PLANNER, CLOCK, ID_GENERATOR } from '../../common/tokens.js';
import { DEFAULTS } from '../../shared/constants.js';
import { todayInTimezone, type Clock } from '../../shared/dates.js';
import { AppError, ERROR_CODES } from '../../shared/errors.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import type { AiPlanner, PlanInput } from '../planner/ai-planner.js';
import { validatePlan } from '../planner/planner.schemas.js';
import { UsersService } from '../users/users.service.js';
import { preparePlan } from './plan.prepare.js';
import { toMission, toSummary } from './visions.mapper.js';
import { VisionsRepository } from './visions.repository.js';
import type { VisionRow } from './visions.rows.js';
import type { VisionInput, VisionPatch } from './visions.schemas.js';

@Injectable()
export class VisionsService {
  constructor(
    @Inject(VisionsRepository) private readonly repository: VisionsRepository,
    @Inject(OwnershipService) private readonly ownership: OwnershipService,
    @Inject(UsersService) private readonly users: UsersService,
    @Inject(AI_PLANNER) private readonly planner: AiPlanner,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly id: () => string,
  ) { }

  private today(userId: string) { return todayInTimezone(this.users.get(userId).timezone, this.clock()); }

  private requireCurrentTargetDate(targetDate: string, today: string) {
    if (targetDate < today) {
      throw new AppError(400, ERROR_CODES.validation, 'Target date must be today or later.');
    }
  }

  private summary(row: VisionRow, today: string) {
    return toSummary(row, this.repository.counts(row.id), this.repository.overdue(row.id, today));
  }

  list(userId: string) {
    const today = this.today(userId);
    return this.repository.list(userId).map((row) => this.summary(row, today));
  }

  get(userId: string, id: string) {
    this.ownership.requireOwned('visions', userId, id);
    const row = this.repository.find(id);
    const rows = this.repository.planRows(id);
    return { ...this.summary(row, this.today(userId)), missions: rows.missions.map((mission) => toMission(mission, rows)) };
  }

  async create(userId: string, input: VisionInput) {
    const planInput: PlanInput = {
      ...input, description: input.description ?? '',
      timezone: this.users.get(userId).timezone, today: this.today(userId)
    };
    this.requireCurrentTargetDate(input.targetDate, planInput.today);
    const plan = validatePlan(await this.planner.generatePlan(planInput), planInput);
    const id = this.id();
    const row: VisionRow = {
      id, user_id: userId, title: input.title, description: planInput.description,
      target_date: input.targetDate, status: 'active', feasibility_score: plan.feasibility.score,
      feasibility_note: plan.feasibility.note, suggested_target_date: plan.feasibility.suggestedTargetDate,
      bottle_color: DEFAULTS.bottleColor, completed_at: null, created_at: this.clock().toISOString()
    };
    this.repository.create(row, preparePlan(plan, id, this.id));
    return this.get(userId, id);
  }

  update(userId: string, id: string, input: VisionPatch) {
    this.ownership.requireOwned('visions', userId, id);
    if (input.targetDate !== undefined) this.requireCurrentTargetDate(input.targetDate, this.today(userId));
    this.repository.update(id, input);
    return this.get(userId, id);
  }

  share(userId: string, id: string) {
    const vision = this.get(userId, id);
    const user = this.users.get(userId);
    return {
      text: `Every small step counts. ${vision.title}: ${vision.bottle.balls} of ${vision.bottle.capacity} steps taken.`,
      balls: vision.bottle.balls, capacity: vision.bottle.capacity, level: user.level, currentStreak: user.currentStreak,
    };
  }

  remove(userId: string, id: string) {
    this.ownership.requireOwned('visions', userId, id);
    this.repository.remove(id);
  }
}
