import { Body, Controller, Delete, HttpCode, Patch, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { ValidatedId, type IdParams } from '../../common/id.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { emptyBody } from '../../shared/validate.js';
import { createActivity, patchActivity, type ActivityInput, type ActivityPatch } from './activities.schemas.js';
import { ActivitiesService } from './activities.service.js';

@Controller()
export class ActivitiesController {
  constructor(private readonly activities: ActivitiesService) { }

  @Post('tasks/:id/activities')
  add(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(createActivity)) input: ActivityInput) { return this.activities.add(user, params.id, input); }

  @Patch('activities/:id')
  update(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(patchActivity)) input: ActivityPatch) { return this.activities.update(user, params.id, input); }

  @Delete('activities/:id')
  @HttpCode(204)
  remove(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(emptyBody.optional())) _input: object | undefined) {
    this.activities.remove(user, params.id);
  }
}
