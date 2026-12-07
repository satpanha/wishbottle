import { Inject, Injectable } from '@nestjs/common';
import { ID_GENERATOR, TRANSACTION_RUNNER } from '../../common/tokens.js';
import type { TransactionRunner } from '../../database/transaction-runner.js';
import { DEFAULTS } from '../../shared/constants.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import { toActivity } from './activities.mapper.js';
import { ActivitiesRepository } from './activities.repository.js';
import { PlanProgressService } from '../visions/plan-progress.service.js';
import type { ActivityInput, ActivityPatch } from './activities.schemas.js';

@Injectable()
export class ActivitiesService {
  constructor(
    @Inject(ActivitiesRepository) private readonly repository: ActivitiesRepository,
    @Inject(OwnershipService) private readonly ownership: OwnershipService,
    @Inject(ID_GENERATOR) private readonly id: () => string,
    @Inject(TRANSACTION_RUNNER) private readonly transactions: TransactionRunner,
    private readonly progress: PlanProgressService,
  ) { }

  add(userId: string, taskId: string, input: ActivityInput) {
    this.ownership.requireOwned('tasks', userId, taskId);
    const row = {
      id: this.id(), task_id: taskId, title: input.title,
      estimated_minutes: input.estimatedMinutes ?? DEFAULTS.estimatedMinutes,
      position: this.repository.nextPosition(taskId), completed_at: null
    };
    this.transactions.run(() => {
      this.repository.insert(row);
      this.progress.refreshTask(taskId);
    });
    return toActivity(row);
  }

  update(userId: string, id: string, input: ActivityPatch) {
    this.ownership.requireOwned('activities', userId, id);
    this.repository.update(id, input);
    return toActivity(this.repository.find(id));
  }

  remove(userId: string, id: string) {
    this.ownership.requireOwned('activities', userId, id);
    const taskId = this.repository.find(id).task_id;
    this.transactions.run(() => {
      this.repository.remove(id);
      this.progress.refreshTask(taskId);
    });
  }
}
