import { z } from 'zod';
import { DEFAULTS, LIMITS, PLANNING } from './shared/constants.js';

const configSchema = z.object({
  anthropicApiKey: z.string().trim().min(1).optional(),
  anthropicModel: z.string().trim().min(1).optional(),
  aiRequests: z.coerce.number().int().positive().default(PLANNING.requests),
  aiWindowMs: z.coerce.number().int().positive().default(PLANNING.windowMs),
  nodeEnv: z.enum(['development', 'test', 'production']).default('development'),
  port: z.coerce.number().int().min(1).max(LIMITS.maxPort).default(DEFAULTS.port),
  databaseFile: z.string().min(1).default(DEFAULTS.databaseFile),
  jwtSecret: z.string().trim().min(LIMITS.minSecret),
  corsOrigins: z.string().default('').transform((value) => value.split(',').map((origin) => origin.trim()).filter(Boolean))
    .pipe(z.array(z.url().refine((value) => {
      const url = new URL(value);
      return ['http:', 'https:'].includes(url.protocol) && url.origin === value;
    }, 'Use an HTTP(S) origin without a path.'))),
  bcryptCost: z.coerce.number().int().min(LIMITS.minBcryptCost).max(DEFAULTS.bcryptCost).default(DEFAULTS.bcryptCost),
}).strict().superRefine((config, context) => {
  if (config.nodeEnv !== 'test' && config.bcryptCost !== DEFAULTS.bcryptCost) {
    context.addIssue({ code: 'custom', path: ['bcryptCost'], message: 'Bcrypt cost must be 12 outside tests.' });
  }
  if (config.nodeEnv === 'production' && !config.corsOrigins.length) {
    context.addIssue({ code: 'custom', path: ['corsOrigins'], message: 'Set CORS_ORIGINS in production.' });
  }
});

export type AppConfig = z.infer<typeof configSchema>;

export function readConfig(env: NodeJS.ProcessEnv = process.env): AppConfig {
  return configSchema.parse({
    anthropicApiKey: env.ANTHROPIC_API_KEY || undefined, anthropicModel: env.ANTHROPIC_MODEL || undefined,
    aiRequests: env.AI_RATE_LIMIT, aiWindowMs: env.AI_RATE_WINDOW_MS,
    nodeEnv: env.NODE_ENV, port: env.PORT, databaseFile: env.DATABASE_FILE,
    jwtSecret: env.JWT_SECRET, corsOrigins: env.CORS_ORIGINS, bcryptCost: env.BCRYPT_COST,
  });
}
