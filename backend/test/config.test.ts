import { expect, test } from 'vitest';
import { readConfig } from '../src/config.js';

const secret = 'configuration-test-secret-with-thirty-two-characters';

test.each([undefined, '', 'short', ' '.repeat(40)])('rejects missing or short JWT_SECRET: %s', (jwtSecret) => {
  expect(() => readConfig({ JWT_SECRET: jwtSecret })).toThrow();
});

test('validates environment values and applies defaults in one place', () => {
  expect(readConfig({ JWT_SECRET: secret })).toMatchObject({
    port: 3000, jwtSecret: secret, databaseFile: './wishbottle.db', bcryptCost: 12, nodeEnv: 'development',
  });
  expect(readConfig({ JWT_SECRET: secret, PORT: '3001', DATABASE_FILE: './custom.db' }))
    .toMatchObject({ port: 3001, databaseFile: './custom.db' });
});

test('permits a lower bcrypt cost only in tests', () => {
  expect(() => readConfig({ JWT_SECRET: secret, BCRYPT_COST: '4' })).toThrow();
  expect(readConfig({ JWT_SECRET: secret, BCRYPT_COST: '4', NODE_ENV: 'test' }).bcryptCost).toBe(4);
});

test.each(['*', 'https://app.example.com/path', 'not-a-url'])('rejects invalid CORS configuration: %s', (corsOrigins) => {
  expect(() => readConfig({ JWT_SECRET: secret, CORS_ORIGINS: corsOrigins })).toThrow();
});

test('requires an explicit CORS allowlist in production', () => {
  expect(() => readConfig({ JWT_SECRET: secret, NODE_ENV: 'production' })).toThrow();
  expect(readConfig({ JWT_SECRET: secret, NODE_ENV: 'production', CORS_ORIGINS: 'https://app.example.com' }).corsOrigins)
    .toEqual(['https://app.example.com']);
});

test('keeps Claude optional and validates the planning rate configuration', () => {
  const config = readConfig({ JWT_SECRET: secret });
  expect(config).toMatchObject({ anthropicApiKey: undefined, anthropicModel: undefined, aiRequests: 10, aiWindowMs: 3_600_000 });
  expect(readConfig({ JWT_SECRET: secret, ANTHROPIC_API_KEY: 'test-key', ANTHROPIC_MODEL: 'configured-model',
    AI_RATE_LIMIT: '2', AI_RATE_WINDOW_MS: '1000' })).toMatchObject({
    anthropicApiKey: 'test-key', anthropicModel: 'configured-model', aiRequests: 2, aiWindowMs: 1000,
  });
});

test.each([{ ANTHROPIC_API_KEY: ' ' }, { ANTHROPIC_MODEL: ' ' }, { AI_RATE_LIMIT: '0' },
  { AI_RATE_LIMIT: '1.5' }, { AI_RATE_WINDOW_MS: '-1' }])('rejects invalid AI configuration: %j', (env) => {
  expect(() => readConfig({ JWT_SECRET: secret, ...env })).toThrow();
});
