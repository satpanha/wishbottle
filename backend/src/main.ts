import 'reflect-metadata';
import { pathToFileURL } from 'node:url';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import { NestFactory } from '@nestjs/core';
import { FastifyAdapter, type NestFastifyApplication } from '@nestjs/platform-fastify';
import { AppModule } from './app.module.js';
import { readConfig, type AppConfig } from './config.js';
import { loggerOptions } from './plugins/security.js';
import { DEFAULTS, LIMITS } from './shared/constants.js';

export function createHttpAdapter(config: AppConfig) {
  return new FastifyAdapter({ bodyLimit: LIMITS.bodyBytes, logger: loggerOptions(config) });
}

export async function configureApplication(app: NestFastifyApplication, config: AppConfig) {
  await app.register(helmet);
  await app.register(cors, {
    origin: config.nodeEnv === 'development' && !config.corsOrigins.length ? true : config.corsOrigins,
    methods: ['GET', 'HEAD', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Authorization', 'Content-Type'],
  });
  app.enableShutdownHooks();
}

export async function bootstrap() {
  const config = readConfig();
  const app = await NestFactory.create<NestFastifyApplication>(AppModule, createHttpAdapter(config), { logger: false });
  try {
    await configureApplication(app, config);
    await app.listen(config.port ?? DEFAULTS.port, '0.0.0.0');
  } catch (error) {
    app.getHttpAdapter().getInstance().log.error({ err: error }, 'Server failed');
    process.exitCode = 1;
    await app.close();
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) await bootstrap();
