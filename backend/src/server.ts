import cors from '@fastify/cors';
import Fastify from 'fastify';

export function buildServer() {
  const server = Fastify({ logger: true });

  server.register(cors, { origin: '*' });
  server.get('/health', async () => ({ ok: true }));

  return server;
}
