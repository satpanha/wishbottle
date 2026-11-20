import { buildApp } from './app.js';
import { readConfig } from './config.js';
import { createContainer } from './container.js';

const config = readConfig();
const server = buildApp(createContainer({ config }));

try {
  await server.listen({
    port: config.port,
    host: '0.0.0.0',
  });
} catch (error) {
  server.log.error(error);
  process.exitCode = 1;
  await server.close();
}
