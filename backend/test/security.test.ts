import Fastify from 'fastify';
import { expect, test } from 'vitest';
import { loggerOptions } from '../src/plugins/security.js';
import { createTestApp } from './helpers/app.js';
import { authFixture } from './helpers/auth.js';

const fixture = authFixture();

test('issued JWTs expire after seven days', async () => {
  const token = await fixture.registerToken();
  const claims = fixture.server.jwt.verify<{ iat: number; exp: number; }>(token);
  expect(claims.exp - claims.iat).toBe(7 * 24 * 60 * 60);
});

test('rejects a correctly signed token that omits the user identifier', async () => {
  const token = fixture.server.jwt.sign({} as { id: string; });
  const response = await fixture.server.inject({ method: 'GET', url: '/me', headers: { authorization: `Bearer ${token}` } });
  expect(response.statusCode).toBe(401);
});

test('helmet headers are enabled', async () => {
  const response = await fixture.server.inject({ method: 'GET', url: '/health' });
  expect(response.headers['x-content-type-options']).toBe('nosniff');
  expect(response.headers['x-frame-options']).toBe('SAMEORIGIN');
});

test('the configured CORS allowlist rejects other origins', async () => {
  const allowed = await fixture.server.inject({ method: 'GET', url: '/health', headers: { origin: 'http://localhost:8080' } });
  const denied = await fixture.server.inject({ method: 'GET', url: '/health', headers: { origin: 'https://untrusted.example.com' } });
  expect(allowed.headers['access-control-allow-origin']).toBe('http://localhost:8080');
  expect(denied.headers['access-control-allow-origin']).toBeUndefined();
});

test.each([
  ['POST', '/visions'], ['PATCH', '/me'], ['DELETE', '/visions/00000000-0000-4000-8000-000000000001'],
])('allows %s preflight for %s without a token', async (method, url) => {
  const response = await fixture.server.inject({ method: 'OPTIONS', url, headers: {
    origin: 'http://localhost:8080', 'access-control-request-method': method,
    'access-control-request-headers': 'authorization,content-type',
  } });
  expect(response.statusCode).toBe(204);
  expect(response.headers['access-control-allow-origin']).toBe('http://localhost:8080');
  expect(response.headers['access-control-allow-methods']?.split(/,\s*/))
    .toEqual(['GET', 'HEAD', 'POST', 'PATCH', 'DELETE', 'OPTIONS']);
  expect(response.headers['access-control-allow-headers']?.toLowerCase().split(/,\s*/))
    .toEqual(['authorization', 'content-type']);
});

test.each(['PATCH', 'DELETE'])('rejects %s preflight from an untrusted origin', async (method) => {
  const response = await fixture.server.inject({ method: 'OPTIONS', url: '/visions/00000000-0000-4000-8000-000000000001', headers: {
    origin: 'https://untrusted.example.com', 'access-control-request-method': method,
    'access-control-request-headers': 'authorization,content-type',
  } });
  expect(response.headers['access-control-allow-origin']).toBeUndefined();
});

test('rejects unknown query parameters', async () => {
  const response = await fixture.server.inject({ method: 'GET', url: '/health?unexpected=true' });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
});

test('rejects bodies larger than 100 KB without echoing submitted content', async () => {
  const response = await fixture.server.inject({
    method: 'POST', url: '/auth/register',
    payload: { email: 'alex@example.com', password: 'private-password', name: 'x'.repeat(101 * 1024) }
  });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect(response.body).not.toContain('private-password');
});

test('applies stricter rate limits to authentication requests', async () => {
  for (let index = 0;index < 10;index++) {
    const response = await fixture.server.inject({ method: 'POST', url: '/auth/login', payload: {} });
    expect(response.statusCode).toBe(400);
  }
  const limited = await fixture.server.inject({ method: 'POST', url: '/auth/login', payload: {} });
  expect(limited.statusCode).toBe(429);
  expect(limited.json().error.code).toBe('RATE_LIMITED');
});

test('applies the global rate limit to other routes', async () => {
  for (let index = 0;index < 100;index++) await fixture.server.inject({ method: 'GET', url: '/health' });
  const response = await fixture.server.inject({ method: 'GET', url: '/health' });
  expect(response.statusCode).toBe(429);
});

test('logger redaction removes credentials and tokens', async () => {
  const { container, server } = createTestApp();
  const settings = loggerOptions({ ...container.config, nodeEnv: 'production' });
  if (!settings) throw new Error('Expected a production logger');
  const lines: string[] = [];
  const loggerApp = Fastify({ logger: { ...settings, stream: { write: (line: string) => { lines.push(line); } } } });
  try {
    loggerApp.log.info({
      password: 'secret-password', token: 'secret-token',
      req: { headers: { authorization: 'Bearer secret-authorization' }, body: { password: 'secret-body' } }
    });
    const output = lines.join('');
    for (const value of ['secret-password', 'secret-token', 'secret-authorization', 'secret-body']) expect(output).not.toContain(value);
    expect(output).toContain('[Redacted]');
  } finally { await loggerApp.close(); await server.close(); }
});
