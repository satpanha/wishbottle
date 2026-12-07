import { Inject, Injectable } from '@nestjs/common';
import { CLOCK } from '../../common/tokens.js';
import type { Clock } from '../../shared/dates.js';
import { isComplete } from '../game/game.rules.js';
import { taskCompletionDate } from '../game/plan-edit.rules.js';
import { PlanRepository } from './plan.repository.js';
import { PlanProgressRepository } from './plan-progress.repository.js';
import { VisionsRepository } from './visions.repository.js';

@Injectable()
export class PlanProgressService {
  constructor(
    private readonly repository: PlanProgressRepository,
    private readonly visions: VisionsRepository,
    private readonly plan: PlanRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) { }

  refreshTask(taskId: string) {
    this.refreshMission(this.plan.findTask(taskId).mission_id);
  }

  refreshMission(missionId: string) {
    this.refresh(this.plan.findMission(missionId).vision_id);
  }

  refresh(visionId: string) {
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
