import { Body, Controller, Delete, Get, HttpCode, Patch, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { ValidatedId, type IdParams } from '../../common/id.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { emptyBody } from '../../shared/validate.js';
import { createVision, patchVision, type VisionInput, type VisionPatch } from './visions.schemas.js';
import { PlannerRateLimitGuard } from './planner-rate-limit.guard.js';
import { ReplanService } from './replan.service.js';
import { VisionsService } from './visions.service.js';

@Controller('visions')
export class VisionsController {
  constructor(private readonly visions: VisionsService, private readonly replanning: ReplanService) { }

  @Post()
  @UseGuards(PlannerRateLimitGuard)
  create(@CurrentUser() user: string, @Body(new ZodValidationPipe(createVision)) input: VisionInput) {
    return this.visions.create(user, input);
  }

  @Get()
  list(@CurrentUser() user: string) { return this.visions.list(user); }

  @Get(':id')
  get(@CurrentUser() user: string, @ValidatedId() params: IdParams) { return this.visions.get(user, params.id); }

  @Get(':id/share')
  share(@CurrentUser() user: string, @ValidatedId() params: IdParams) { return this.visions.share(user, params.id); }

  @Post(':id/replan')
  @HttpCode(200)
  @UseGuards(PlannerRateLimitGuard)
  replan(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(emptyBody.optional())) _input: object | undefined) {
    return this.replanning.replan(user, params.id);
  }

  @Patch(':id')
  update(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(patchVision)) input: VisionPatch) { return this.visions.update(user, params.id, input); }

  @Delete(':id')
  @HttpCode(204)
  remove(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(emptyBody.optional())) _input: object | undefined) {
    this.visions.remove(user, params.id);
  }
}
