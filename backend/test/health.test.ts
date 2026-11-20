import { expect, test } from 'vitest';
import { buildServer } from '../src/server.js';

test('GET /health returns ok and allows cross-origin requests', async () => {
  const server = buildServer();

  try {
    const response = await server.inject({
      method: 'GET',
      url: '/health',
      headers: { origin: 'http://localhost:8080' },
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ ok: true });
    expect(response.headers['access-control-allow-origin']).toBe('*');
  } finally {
    await server.close();
  }
});
