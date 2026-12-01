export const ERROR_CODES = {
  validation: 'VALIDATION_ERROR', unauthorized: 'UNAUTHORIZED', notFound: 'NOT_FOUND',
  duplicateEmail: 'EMAIL_EXISTS', credentials: 'INVALID_CREDENTIALS',
  alreadyCompleted: 'ALREADY_COMPLETED', internal: 'INTERNAL_ERROR', rateLimit: 'RATE_LIMITED',
} as const;

export class AppError extends Error {
  constructor(
    public readonly statusCode: 400 | 401 | 404 | 409 | 500,
    public readonly code: string,
    message: string,
  ) { super(message); }
}

export function notFound() {
  return new AppError(404, ERROR_CODES.notFound, 'The requested resource was not found.');
}

export function unauthorized() {
  return new AppError(401, ERROR_CODES.unauthorized, 'Please log in to continue.');
}
