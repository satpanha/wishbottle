import { forwardRef, Module } from '@nestjs/common';
import { CommonModule } from '../../common/common.module.js';
import { UsersModule } from '../users/users.module.js';
import { VisionsModule } from '../visions/visions.module.js';
import { ActivitiesController } from './activities.controller.js';
import { ActivitiesRepository } from './activities.repository.js';
import { ActivitiesService } from './activities.service.js';
import { CompletionController } from './completion.controller.js';
import { CompletionRepository } from './completion.repository.js';
import { CompletionService } from './completion.service.js';

@Module({
  imports: [CommonModule, UsersModule, forwardRef(() => VisionsModule)],
  controllers: [ActivitiesController, CompletionController],
  providers: [ActivitiesRepository, ActivitiesService, CompletionRepository, CompletionService], exports: [ActivitiesRepository],
})
export class ActivitiesModule { }
