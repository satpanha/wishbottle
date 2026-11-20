import { expect, test } from 'vitest';
import { authFixture, credentials } from './helpers/auth.js';

const fixture = authFixture();

test('logs in successfully and returns the same public user', async () => {
  const registration = await fixture.register();
  const response = await fixture.server.inject({
    method: 'POST', url: '/auth/login',
    payload: { email: 'ALEX@example.com', password: credentials.password },
  });

  expect(response.statusCode).toBe(200);
  expect(response.json().user).toEqual(registration.json().user);
  expect(fixture.server.jwt.verify(response.json().token)).toMatchObject({
    id: registration.json().user.id,
  });
});

test.each([
  { email: credentials.email, password: 'wrong password' },
  { email: 'unknown@example.com', password: credentials.password },
])('rejects invalid credentials with the same 401 response: $email', async (payload) => {
  await fixture.register();
  const response = await fixture.server.inject({ method: 'POST', url: '/auth/login', payload });

  expect(response.statusCode).toBe(401);
  expect(response.json()).toEqual({
    error: {
      code: 'INVALID_CREDENTIALS', message: 'Email or password is incorrect.',
    }
  });
});

test('passwords differing after byte 72 are not treated as equal', async () => {
  const password = 'a'.repeat(80);
  await fixture.register({ ...credentials, password });
  const correct = await fixture.server.inject({
    method: 'POST', url: '/auth/login', payload: { email: credentials.email, password },
  });
  const incorrect = await fixture.server.inject({
    method: 'POST', url: '/auth/login',
    payload: { email: credentials.email, password: `${password}b` },
  });

  expect(correct.statusCode).toBe(200);
  expect(incorrect.statusCode).toBe(401);
});

test('validates login bodies', async () => {
  const response = await fixture.server.inject({
    method: 'POST', url: '/auth/login', payload: { email: credentials.email },
  });
  expect(response.statusCode).toBe(400);
  expect(response.json().error.code).toBe('VALIDATION_ERROR');
});
