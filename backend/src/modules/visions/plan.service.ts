import { Inject, Injectable } from '@nestjs/common';
import { ID_GENERATOR, TRANSACTION_RUNNER } from '../../common/tokens.js';
import type { TransactionRunner } from '../../database/transaction-runner.js';
import { OwnershipService } from '../../shared/ownership.service.js';
import { ActivitiesRepository } from '../activities/activities.repository.js';
import { toMission, toTask } from './visions.mapper.js';
import { PlanRepository } from './plan.repository.js';
import { PlanProgressService } from './plan-progress.service.js';
import type { MissionPatch, TaskInput, TaskPatch } from './visions.schemas.js';

@Injectable()
export class PlanService {
  constructor(
    @Inject(PlanRepository) private readonly repository: PlanRepository,
    @Inject(ActivitiesRepository) private readonly activities: ActivitiesRepository,
    @Inject(OwnershipService) private readonly ownership: OwnershipService,
    @Inject(ID_GENERATOR) private readonly id: () => string,
    @Inject(TRANSACTION_RUNNER) private readonly transactions: TransactionRunner,
    private readonly progress: PlanProgressService,
  ) { }

  private task(id: string) {
    const row = this.repository.findTask(id);
    const visionId = this.repository.findMission(row.mission_id).vision_id;
    return toTask(row, this.activities.listForVision(visionId));
  }

  updateMission(userId: string, id: string, input: MissionPatch) {
    this.ownership.requireOwned('missions', userId, id);
    this.repository.updateMission(id, input);
    const row = this.repository.findMission(id);
    return toMission(row, {
      tasks: this.repository.tasksForVision(row.vision_id),
      activities: this.activities.listForVision(row.vision_id)
    });
  }

  addTask(userId: string, missionId: string, input: TaskInput) {
    this.ownership.requireOwned('missions', userId, missionId);
    const id = this.id();
    this.transactions.run(() => {
      this.repository.insertTask({
        id, mission_id: missionId, title: input.title, description: input.description ?? '',
        due_date: input.dueDate, position: this.repository.nextTaskPosition(missionId), completed_at: null
      });
      this.progress.refreshMission(missionId);
    });
    return this.task(id);
  }

  updateTask(userId: string, id: string, input: TaskPatch) {
    this.ownership.requireOwned('tasks', userId, id);
    this.repository.updateTask(id, input);
    return this.task(id);
  }

  removeMission(userId: string, id: string) {
    this.ownership.requireOwned('missions', userId, id);
    const visionId = this.repository.findMission(id).vision_id;
    this.transactions.run(() => {
      this.repository.removeMission(id);
      this.progress.refresh(visionId);
    });
  }

  removeTask(userId: string, id: string) {
    this.ownership.requireOwned('tasks', userId, id);
    const missionId = this.repository.findTask(id).mission_id;
    this.transactions.run(() => {
      this.repository.removeTask(id);
      this.progress.refreshMission(missionId);
    });
  }
}
