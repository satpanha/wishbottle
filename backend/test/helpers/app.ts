import { buildApp } from '../../src/app.js';
import { readConfig, type AppConfig } from '../../src/config.js';
import { createContainer } from '../../src/container.js';
import type { AiPlanner } from '../../src/modules/planner/ai-planner.js';
import type { Clock } from '../../src/shared/dates.js';

export function createTestApp(options: { config?: Partial<AppConfig>; planner?: AiPlanner; clock?: Clock; } = {}) {
  const defaults = readConfig({
    NODE_ENV: 'test', DATABASE_FILE: ':memory:',
    JWT_SECRET: 'test-secret-only-at-least-thirty-two-characters', BCRYPT_COST: '4',
    CORS_ORIGINS: 'http://localhost:8080'
  });
  const container = createContainer({ ...options, config: { ...defaults, ...options.config } });
  return { server: buildApp(container), db: container.db, container };
}
