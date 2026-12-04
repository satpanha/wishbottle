import type { AppConfig } from '../config.js';

export function loggerOptions(config: AppConfig) {
  if (config.nodeEnv === 'test') return false;
  return {
    level: 'info',
    redact: ['req.headers.authorization', 'req.headers.cookie', 'password', 'token',
      'body.password', 'body.token', 'req.body.password', 'req.body.token', 'headers.authorization', 'req.headers.x-api-key', 'headers.x-api-key',
      'apiKey', 'anthropicApiKey', 'ANTHROPIC_API_KEY', '*.apiKey', '*.anthropicApiKey',
      'prompt', 'prompts', 'messages', 'system', 'content', 'output', 'modelOutput',
      '*.prompt', '*.messages', '*.content', '*.output', '*.system', '*.ANTHROPIC_API_KEY',
      'body', 'req.body', 'res.body', 'err'],
  };
}
