import type { TransactionRunner } from '../../database/transaction-runner.js';
import { Inject, Injectable } from '@nestjs/common';
import { CLOCK, ID_GENERATOR, RANDOM, TRANSACTION_RUNNER } from '../../common/tokens.js';
import { ENCOURAGEMENTS, REFLECTION_PROMPTS } from '../../shared/constants.js';
import type { Clock } from '../../shared/dates.js';
import { AppError, ERROR_CODES } from '../../shared/errors.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import type { MessagePicker } from '../../shared/random.js';
import { completionBadges } from '../game/badge.rules.js';
import { bottleAfterCompletion, completionXp, isComplete, levelForXp, streakAfterCompletion } from '../game/game.rules.js';
import { UsersService } from '../users/users.service.js';
import { VisionsRepository } from '../visions/visions.repository.js';
import { toActivity } from './activities.mapper.js';
import { ActivitiesRepository } from './activities.repository.js';
import { CompletionRepository } from './completion.repository.js';
import type { CompleteResult } from './completion.schemas.js';

@Injectable()
export class CompletionService {
  constructor(
    @Inject(TRANSACTION_RUNNER) private readonly transactions: TransactionRunner,
    @Inject(CompletionRepository) private readonly repository: CompletionRepository,
    @Inject(ActivitiesRepository) private readonly activities: ActivitiesRepository,
    @Inject(VisionsRepository) private readonly visions: VisionsRepository,
    @Inject(UsersService) private readonly users: UsersService,
    @Inject(OwnershipService) private readonly ownership: OwnershipService,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(RANDOM) private readonly pick: MessagePicker,
    @Inject(ID_GENERATOR) private readonly id: () => string,
  ) { }

  complete(userId: string, id: string): CompleteResult {
    return this.transactions.run(() => this.completeOwned(userId, id));
  }

  private completeOwned(userId: string, id: string): CompleteResult {
    this.ownership.requireOwned('activities', userId, id);
    const activity = this.activities.find(id);
    this.requireIncomplete(activity.completed_at);
    const now = this.clock();
    const context = this.repository.context(id);
    const counts = this.repository.taskCounts(context.task_id);
    const taskCompleted = isComplete({ ...counts, balls: counts.balls + 1 });
    const bottle = bottleAfterCompletion(this.visions.counts(context.vision_id), context.vision_completed_at);
    this.repository.completeActivity(id, now.toISOString());
    if (taskCompleted) this.repository.completeTask(context.task_id, now.toISOString());
    if (bottle.justFilled) this.repository.completeVision(context.vision_id, now.toISOString());
    const xpGained = completionXp(taskCompleted, bottle.justFilled);
    const user = this.advanceUser(userId, xpGained, now);
    return {
      activity: toActivity({ ...activity, completed_at: now.toISOString() }), xpGained, user,
      bottle: { visionId: context.vision_id, ...bottle }, taskCompleted,
      newBadges: this.users.awardBadges(userId, completionBadges(user, bottle.justFilled), now.toISOString()),
      encouragement: this.pick(ENCOURAGEMENTS), reflectionPrompt: this.pick(REFLECTION_PROMPTS),
    };
  }

  private requireIncomplete(completedAt: string | null) {
    if (completedAt !== null) throw new AppError(409, ERROR_CODES.alreadyCompleted, 'This activity is already completed.');
  }

  private advanceUser(userId: string, gained: number, now: Date) {
    const previous = this.users.get(userId);
    const xp = previous.xp + gained;
    const level = levelForXp(xp);
    const streak = streakAfterCompletion(previous, now, previous.timezone);
    this.users.updateProgress(userId, { xp, level, ...streak });
    return { xp, level, leveledUp: level > previous.level,
      currentStreak: streak.currentStreak, longestStreak: streak.longestStreak };
  }

  reflect(userId: string, activityId: string, text: string) {
    return this.transactions.run(() => {
      this.ownership.requireOwned('activities', userId, activityId);
      const id = this.id();
      const at = this.clock().toISOString();
      this.repository.insertReflection(id, userId, activityId, text, at);
      this.users.awardReflectionBadge(userId, at);
      return { id };
    });
  }
}
