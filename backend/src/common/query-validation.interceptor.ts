import { Injectable, type CallHandler, type ExecutionContext, type NestInterceptor } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { emptyQuery } from '../shared/validate.js';
import { ZodValidationPipe } from './zod-validation.pipe.js';

@Injectable()
export class QueryValidationInterceptor implements NestInterceptor {
  private readonly pipe = new ZodValidationPipe(emptyQuery);

  intercept(context: ExecutionContext, next: CallHandler) {
    this.pipe.transform(context.switchToHttp().getRequest<FastifyRequest>().query);
    return next.handle();
  }
}
