import { expect, test } from 'vitest';
import { authFixture, credentials } from './helpers/auth.js';

const fixture = authFixture();

test('returns /me with a valid token and computed XP fields', async () => {
  const token = await fixture.registerToken();
  fixture.db.prepare('UPDATE users SET xp = 245, level = 3').run();
  const response = await fixture.server.inject({
    method: 'GET', url: '/me', headers: { authorization: `Bearer ${token}` },
  });

  expect(response.statusCode).toBe(200);
  expect(response.json()).toMatchObject({
    email: credentials.email, xp: 245, level: 3, xpIntoLevel: 45,
    xpForNextLevel: 100, badges: [],
  });
  expect(response.json()).not.toHaveProperty('password_hash');
});

test.each(['GET', 'PATCH'] as const)('protects %s /me without a token', async (method) => {
  const response = await fixture.server.inject({ method, url: '/me' });
  expect(response.statusCode).toBe(401);
  expect(response.json()).toEqual({
    error: {
      code: 'UNAUTHORIZED', message: 'Please log in to continue.',
    }
  });
});

test.each([
  { label: 'an invalid token', kind: 'invalid-token' },
  { label: 'an expired token', kind: 'expired' },
  { label: 'a token for a missing user', kind: 'missing-user' },
])('rejects $label', async ({ kind }) => {
  const validToken = await fixture.registerToken();
  const id = fixture.server.jwt.verify<{ id: string; }>(validToken).id;
  const token = kind === 'expired'
    ? fixture.server.jwt.sign({ id }, { expiresIn: '-1s' })
    : kind === 'missing-user'
      ? fixture.server.jwt.sign({ id: 'unknown-user' })
      : kind;
  if (kind === 'expired') {
    const claims = fixture.server.jwt.decode<{ exp: number; }>(token);
    expect(claims?.exp).toBeLessThan(Date.now() / 1000);
  }
  const response = await fixture.server.inject({
    method: 'GET', url: '/me', headers: { authorization: `Bearer ${token}` },
  });

  expect(response.statusCode).toBe(401);
  expect(response.json().error.code).toBe('UNAUTHORIZED');
});

test('rejects an expired token created with a backdated issued-at claim', async () => {
  const validToken = await fixture.registerToken();
  const { id } = fixture.server.jwt.verify<{ id: string; }>(validToken);
  const payload = { id, iat: 1 };
  const token = fixture.server.jwt.sign(payload);
  const claims = fixture.server.jwt.decode<{ exp: number; }>(token);
  expect(claims?.exp).toBeLessThan(Date.now() / 1000);

  const response = await fixture.server.inject({
    method: 'GET', url: '/me', headers: { authorization: `Bearer ${token}` },
  });
  expect(response.statusCode).toBe(401);
  expect(response.json().error.code).toBe('UNAUTHORIZED');
});

test('updates only the authenticated profile and preserves omitted fields', async () => {
  const token = await fixture.registerToken();
  const other = await fixture.register({ ...credentials, email: 'other@example.com', name: 'Other' });
  const headers = { authorization: `Bearer ${token}` };
  const renamed = await fixture.server.inject({
    method: 'PATCH', url: '/me', headers, payload: { name: ' Alex Updated ' },
  });
  const moved = await fixture.server.inject({
    method: 'PATCH', url: '/me', headers, payload: { timezone: 'Asia/Bangkok' },
  });
  const fetched = await fixture.server.inject({ method: 'GET', url: '/me', headers });
  const otherProfile = await fixture.server.inject({
    method: 'GET', url: '/me', headers: { authorization: `Bearer ${other.json().token}` },
  });

  expect(renamed.statusCode).toBe(200);
  expect(renamed.json()).toMatchObject({ name: 'Alex Updated', timezone: 'Asia/Phnom_Penh' });
  expect(moved.statusCode).toBe(200);
  expect(moved.json()).toMatchObject({ name: 'Alex Updated', timezone: 'Asia/Bangkok' });
  expect(fetched.json()).toEqual(moved.json());
  expect(otherProfile.json()).toEqual(other.json().user);
});

test.each([
  { label: 'empty name', payload: { name: '' } },
  { label: 'null name', payload: { name: null } },
  { label: 'invalid timezone', payload: { timezone: 'Not/A_Timezone' } },
  { label: 'null timezone', payload: { timezone: null } },
  { label: 'forbidden XP field', payload: { xp: 1000 } },
  { label: 'forbidden email field', payload: { email: 'new@example.com' } },
])('validates profile updates ($label) without changing stored data', async ({ payload }) => {
  const token = await fixture.registerToken();
  const headers = { authorization: `Bearer ${token}` };
  const response = await fixture.server.inject({ method: 'PATCH', url: '/me', headers, payload });
  const profile = await fixture.server.inject({ method: 'GET', url: '/me', headers });

  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
  expect(profile.json()).toMatchObject({ name: 'Alex', timezone: 'Asia/Phnom_Penh', xp: 0 });
});

test('allows an empty optional profile update', async () => {
  const token = await fixture.registerToken();
  const response = await fixture.server.inject({
    method: 'PATCH', url: '/me', headers: { authorization: `Bearer ${token}` }, payload: {},
  });
  expect(response.statusCode).toBe(200);
  expect(response.json().name).toBe('Alex');
});

test('formats unknown routes as 404 errors', async () => {
  const token = await fixture.registerToken();
  const response = await fixture.server.inject({ method: 'GET', url: '/missing', headers: { authorization: `Bearer ${token}` } });
  expect(response.statusCode).toBe(404);
  expect(response.json()).toEqual({
    error: {
      code: 'NOT_FOUND', message: 'The requested resource was not found.',
    }
  });
});

test('closes its database when the server closes', async () => {
  await fixture.server.close();
  expect(fixture.db.open).toBe(false);
});
