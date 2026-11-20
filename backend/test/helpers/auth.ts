import { afterEach, beforeEach, expect } from 'vitest';
import { createTestApp } from './app.js';

export const credentials = { email: 'alex@example.com', password: 'a private password', name: 'Alex' };

export function authFixture() {
  let context: ReturnType<typeof createTestApp>;
  beforeEach(async () => { context = createTestApp(); await context.server.ready(); });
  afterEach(async () => { await context.server.close(); });
  async function register(payload = credentials) {
    return context.server.inject({ method: 'POST', url: '/auth/register', payload });
  }
  async function registerToken() {
    const response = await register();
    expect(response.statusCode).toBe(201);
    return response.json().token as string;
  }
  return { get server() { return context.server; }, get db() { return context.db; }, register, registerToken };
}
