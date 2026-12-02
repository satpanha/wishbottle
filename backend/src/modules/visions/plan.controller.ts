import { Body, Controller, Delete, HttpCode, Patch, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { ValidatedId, type IdParams } from '../../common/id.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { emptyBody } from '../../shared/validate.js';
import { PlanService } from './plan.service.js';
import { createTask, patchMission, patchTask, type MissionPatch, type TaskInput, type TaskPatch } from './visions.schemas.js';

@Controller()
export class PlanController {
  constructor(private readonly plan: PlanService) { }

  @Patch('missions/:id')
  updateMission(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(patchMission)) input: MissionPatch) { return this.plan.updateMission(user, params.id, input); }

  @Post('missions/:id/tasks')
  addTask(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(createTask)) input: TaskInput) { return this.plan.addTask(user, params.id, input); }

  @Patch('tasks/:id')
  updateTask(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(patchTask)) input: TaskPatch) { return this.plan.updateTask(user, params.id, input); }

  @Delete('missions/:id')
  @HttpCode(204)
  removeMission(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(emptyBody.optional())) _input: object | undefined) {
    this.plan.removeMission(user, params.id);
  }

  @Delete('tasks/:id')
  @HttpCode(204)
  removeTask(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(emptyBody.optional())) _input: object | undefined) {
    this.plan.removeTask(user, params.id);
  }
}
