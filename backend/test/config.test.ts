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
