import type { AppConfig } from '../config.js';

export function loggerOptions(config: AppConfig) {
  if (config.nodeEnv === 'test') return false;
  return {
    level: 'info',
    redact: ['req.headers.authorization', 'req.headers.cookie', 'password', 'token',
      'body.password', 'body.token', 'req.body.password', 'req.body.token', 'headers.authorization'],
  };
}
