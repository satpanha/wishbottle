import type { FastifyInstance } from 'fastify';
import { ZodError } from 'zod';
import { AppError, ERROR_CODES } from '../shared/errors.js';

function errorResponse(error: unknown) {
  if (error instanceof AppError) return error;
  if (error instanceof ZodError) {
    const message = error.issues.map((issue) => `${issue.path.join('.') || 'body'}: ${issue.message}`).join('; ');
    return { statusCode: 400, code: ERROR_CODES.validation, message };
  }
  const status = (error as { statusCode?: number; })?.statusCode;
  if (status === 429) return { statusCode: 429, code: ERROR_CODES.rateLimit, message: 'Please try again in a moment.' };
  if (status === 400 || status === 413 || status === 415) {
    return { statusCode: 400, code: ERROR_CODES.validation, message: 'Please send a valid JSON request.' };
  }
  return { statusCode: 500, code: ERROR_CODES.internal, message: 'Something went wrong. Please try again.' };
}

export function registerErrorHandler(app: FastifyInstance) {
  app.setErrorHandler((error, request, reply) => {
    const formatted = errorResponse(error);
    if (formatted.statusCode >= 500) request.log.error({ err: error }, 'Request failed');
    if (formatted.statusCode === 401) request.log.warn({ code: formatted.code }, 'Authentication failed');
    return reply.code(formatted.statusCode).send({ error: { code: formatted.code, message: formatted.message } });
  });
  app.setNotFoundHandler((_request, reply) => reply.code(404).send({
    error: { code: ERROR_CODES.notFound, message: 'The requested resource was not found.' },
  }));
}
