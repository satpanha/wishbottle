import { Inject, Injectable } from '@nestjs/common';
import { ID_GENERATOR } from '../../common/tokens.js';
import { DEFAULTS } from '../../shared/constants.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import { toActivity } from './activities.mapper.js';
import { ActivitiesRepository } from './activities.repository.js';
import type { ActivityInput, ActivityPatch } from './activities.schemas.js';

@Injectable()
export class ActivitiesService {
  constructor(
    @Inject(ActivitiesRepository) private readonly repository: ActivitiesRepository,
    @Inject(OwnershipService) private readonly ownership: OwnershipService,
    @Inject(ID_GENERATOR) private readonly id: () => string,
  ) { }

  add(userId: string, taskId: string, input: ActivityInput) {
    this.ownership.requireOwned('tasks', userId, taskId);
    const row = {
      id: this.id(), task_id: taskId, title: input.title,
      estimated_minutes: input.estimatedMinutes ?? DEFAULTS.estimatedMinutes,
      position: this.repository.nextPosition(taskId), completed_at: null
    };
    this.repository.create(row);
    return toActivity(row);
  }

  update(userId: string, id: string, input: ActivityPatch) {
    this.ownership.requireOwned('activities', userId, id);
    this.repository.update(id, input);
    return toActivity(this.repository.find(id));
  }

  remove(userId: string, id: string) {
    this.ownership.requireOwned('activities', userId, id);
    this.repository.remove(id);
  }
}
