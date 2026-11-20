import type { FastifyInstance, InjectOptions } from 'fastify';
import { expect } from 'vitest';

export async function expectJson<T>(server: FastifyInstance, options: InjectOptions, statusCode: number): Promise<T> {
  const response = await server.inject(options);
  expect(response.statusCode).toBe(statusCode);
  return response.json<T>();
}
