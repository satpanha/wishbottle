import { Catch, HttpException, NotFoundException, type ArgumentsHost, type ExceptionFilter } from '@nestjs/common';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { ZodError } from 'zod';
import { AppError, ERROR_CODES, notFound } from '../shared/errors.js';
import { emptyQuery } from '../shared/validate.js';
import { ZodValidationPipe } from './zod-validation.pipe.js';

function errorResponse(error: unknown) {
  if (error instanceof AppError) return error;
  if (error instanceof ZodError) {
    const message = error.issues.map((issue) => `${issue.path.join('.') || 'body'}: ${issue.message}`).join('; ');
    return { statusCode: 400, code: ERROR_CODES.validation, message };
  }
  const status = error instanceof HttpException ? error.getStatus() : (error as { statusCode?: number; })?.statusCode;
  if (status === 404) return notFound();
  if (status === 429) return { statusCode: 429, code: ERROR_CODES.rateLimit, message: 'Please try again in a moment.' };
  if (status === 400 || status === 413 || status === 415) {
    return { statusCode: 400, code: ERROR_CODES.validation, message: 'Please send a valid JSON request.' };
  }
  return { statusCode: 500, code: ERROR_CODES.internal, message: 'Something went wrong. Please try again.' };
}

@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly queryPipe = new ZodValidationPipe(emptyQuery);

  catch(error: unknown, host: ArgumentsHost) {
    const request = host.switchToHttp().getRequest<FastifyRequest>();
    const reply = host.switchToHttp().getResponse<FastifyReply>();
    let formatted = errorResponse(error);
    // Nest's unmatched-route handler bypasses the query interceptor.
    if (error instanceof NotFoundException) {
      try { this.queryPipe.transform(request.query); }
      catch (validationError) { formatted = errorResponse(validationError); }
    }
    if (formatted.statusCode >= 500) request.log.error({ err: error }, 'Request failed');
    if (formatted.statusCode === 401) request.log.warn({ code: formatted.code }, 'Authentication failed');
    return reply.code(formatted.statusCode).send({ error: { code: formatted.code, message: formatted.message } });
  }
}
