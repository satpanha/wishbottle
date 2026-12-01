import { expect, test } from 'vitest';
import { authFixture, credentials } from './helpers/auth.js';

const fixture = authFixture();

test('registers a user with the exact public shape and stores only a password hash', async () => {
  const response = await fixture.register();
  const body = response.json();

  expect(response.statusCode).toBe(201);
  expect(body).toEqual({
    token: expect.any(String),
    user: {
      id: expect.stringMatching(/^[0-9a-f-]{36}$/), email: credentials.email, name: 'Alex',
      timezone: 'Asia/Phnom_Penh', xp: 0, level: 1, xpIntoLevel: 0, xpForNextLevel: 100,
      currentStreak: 0, longestStreak: 0, lastActiveDate: null, badges: [],
    },
  });
  expect(fixture.server.jwt.verify(body.token)).toMatchObject({ id: body.user.id });

  const stored = fixture.db.prepare('SELECT password_hash, created_at FROM users').get() as {
    password_hash: string; created_at: string;
  };
  expect(stored.password_hash).not.toBe(credentials.password);
  expect(stored.password_hash).toMatch(/^\$2[aby]\$04\$/);
  expect(new Date(stored.created_at).toISOString()).toBe(stored.created_at);
});

test('rejects a duplicate email with 409, including normalized variants', async () => {
  await fixture.register();
  const response = await fixture.register({ ...credentials, email: ' ALEX@example.com ' });

  expect(response.statusCode).toBe(409);
  expect(response.json()).toEqual({
    error: {
      code: 'EMAIL_EXISTS', message: 'An account with this email already exists.',
    }
  });
  expect(fixture.db.prepare('SELECT COUNT(*) AS count FROM users').get()).toEqual({ count: 1 });
});

test.each([
  { ...credentials, email: 'invalid' },
  { ...credentials, password: 'short' },
  { ...credentials, name: '  ' },
  { email: credentials.email, name: 'Alex' },
  { ...credentials, xp: 1000 },
])('validates registration bodies (case %#)', async (payload) => {
  const response = await fixture.server.inject({ method: 'POST', url: '/auth/register', payload });

  expect(response.statusCode).toBe(400);
  expect(response.json()).toEqual({
    error: {
      code: 'VALIDATION_ERROR', message: expect.any(String),
    }
  });
  expect(fixture.db.prepare('SELECT COUNT(*) AS count FROM users').get()).toEqual({ count: 0 });
});

test('rejects malformed JSON in the contract error format', async () => {
  const response = await fixture.server.inject({
    method: 'POST', url: '/auth/register',
    headers: { 'content-type': 'application/json' }, payload: '{',
  });

  expect(response.statusCode).toBe(400);
  expect(response.json()).toEqual({
    error: {
      code: 'VALIDATION_ERROR', message: expect.any(String),
    }
  });
});
