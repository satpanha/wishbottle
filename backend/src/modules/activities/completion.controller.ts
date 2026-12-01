import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { ValidatedId, type IdParams } from '../../common/id.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { completionBody, reflectionBody } from './completion.schemas.js';
import { CompletionService } from './completion.service.js';

@Controller('activities/:id')
export class CompletionController {
  constructor(private readonly completion: CompletionService) { }

  @Post('complete')
  @HttpCode(200)
  complete(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(completionBody.optional().transform((value) => value ?? {}))) _input: object) {
    return this.completion.complete(user, params.id);
  }

  @Post('reflection')
  reflect(@CurrentUser() user: string, @ValidatedId() params: IdParams,
    @Body(new ZodValidationPipe(reflectionBody)) input: { text: string; }) {
    return this.completion.reflect(user, params.id, input.text);
  }
}
