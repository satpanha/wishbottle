import { forwardRef, Module } from '@nestjs/common';
import { CommonModule } from '../../common/common.module.js';
import { ActivitiesModule } from '../activities/activities.module.js';
import { PlannerModule } from '../planner/planner.module.js';
import { UsersModule } from '../users/users.module.js';
import { ReplanRepository } from './replan.repository.js';
import { ReplanService } from './replan.service.js';
import { PlannerRateLimitGuard } from './planner-rate-limit.guard.js';
import { PlanController } from './plan.controller.js';
import { PlanRepository } from './plan.repository.js';
import { PlanService } from './plan.service.js';
import { PlanProgressRepository } from './plan-progress.repository.js';
import { PlanProgressService } from './plan-progress.service.js';
import { VisionsController } from './visions.controller.js';
import { VisionsRepository } from './visions.repository.js';
import { VisionsService } from './visions.service.js';

@Module({
  imports: [CommonModule, UsersModule, PlannerModule, forwardRef(() => ActivitiesModule)],
  controllers: [VisionsController, PlanController],
  providers: [PlannerRateLimitGuard, ReplanRepository, ReplanService, PlanRepository, PlanService,
    PlanProgressRepository, PlanProgressService, VisionsRepository, VisionsService],
  exports: [PlanRepository, PlanProgressService, VisionsRepository],
})
export class VisionsModule { }
