import { expect, test } from 'vitest';
import { createTestApp } from './helpers/app.js';

test('GET /health returns ok and allows cross-origin requests', async () => {
  const { server } = createTestApp();

  try {
    const response = await server.inject({
      method: 'GET',
      url: '/health',
      headers: { origin: 'http://localhost:8080' },
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ ok: true });
    expect(response.headers['access-control-allow-origin']).toBe('http://localhost:8080');
  } finally {
    await server.close();
  }
});
