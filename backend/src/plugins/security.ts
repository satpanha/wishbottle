import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import type { FastifyInstance } from 'fastify';
import type { AppConfig } from '../config.js';
import { DEFAULTS } from '../shared/constants.js';
import { emptyQuery } from '../shared/validate.js';

export function loggerOptions(config: AppConfig) {
  if (config.nodeEnv === 'test') return false;
  return {
    level: 'info',
    redact: ['req.headers.authorization', 'req.headers.cookie', 'password', 'token',
      'body.password', 'body.token', 'req.body.password', 'req.body.token', 'headers.authorization'],
  };
}

export function registerSecurity(app: FastifyInstance, config: AppConfig) {
  app.register(helmet);
  app.register(cors, {
    origin: config.nodeEnv === 'development' && !config.corsOrigins.length
      ? true : config.corsOrigins
  });
  app.register(rateLimit, {
    max: DEFAULTS.globalRequests, timeWindow: DEFAULTS.rateWindow,
    keyGenerator: (request) => request.ip
  });
  app.addHook('preValidation', async (request) => { emptyQuery.parse(request.query); });
}
