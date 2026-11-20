import { buildServer } from './server.js';

const server = buildServer();

try {
  await server.listen({
    port: Number(process.env.PORT ?? 3000),
    host: '0.0.0.0',
  });
} catch (error) {
  server.log.error(error);
  process.exitCode = 1;
  await server.close();
}
