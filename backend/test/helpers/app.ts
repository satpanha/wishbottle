import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import type { NestFastifyApplication } from '@nestjs/platform-fastify';
import type { FastifyInstance, InjectOptions } from 'fastify';
import { AppModule } from '../../src/app.module.js';
import { readConfig, type AppConfig } from '../../src/config.js';
import { openDatabase } from '../../src/db.js';
import { configureApplication, createHttpAdapter } from '../../src/main.js';
import { AI_PLANNER, APP_CONFIG, CLOCK, DATABASE, RANDOM } from '../../src/common/tokens.js';
import type { AiPlanner } from '../../src/modules/planner/ai-planner.js';
import { MockPlanner } from '../../src/modules/planner/mock-planner.js';
import type { MessagePicker } from '../../src/shared/random.js';
import type { Clock } from '../../src/shared/dates.js';

type Options = { config?: Partial<AppConfig>; planner?: AiPlanner; clock?: Clock; pick?: MessagePicker; };

export function createTestApp(options: Options = {}) {
  const defaults = readConfig({
    NODE_ENV: 'test', DATABASE_FILE: ':memory:',
    JWT_SECRET: 'test-secret-only-at-least-thirty-two-characters', BCRYPT_COST: '4',
    CORS_ORIGINS: 'http://localhost:8080'
  });
  const config = { ...defaults, ...options.config };
  const db = openDatabase(':memory:');
  const adapter = createHttpAdapter(config);
  const native = adapter.getInstance<FastifyInstance>();
  const started = startTestApp(options, config, db, adapter);
  const server = testServer(native, started);
  return { server, db, container: { config } };
}

async function startTestApp(options: Options, config: AppConfig, db: ReturnType<typeof openDatabase>,
  adapter: ReturnType<typeof createHttpAdapter>) {
  const module = await Test.createTestingModule({ imports: [AppModule] })
    .overrideProvider(APP_CONFIG).useValue(config)
    .overrideProvider(DATABASE).useValue(db)
    .overrideProvider(AI_PLANNER).useValue(options.planner ?? new MockPlanner())
    .overrideProvider(CLOCK).useValue(options.clock ?? (() => new Date()))
    .overrideProvider(RANDOM).useValue(options.pick ?? ((messages: readonly string[]) => messages[0]))
    .compile();
  const app = module.createNestApplication<NestFastifyApplication>(adapter, { logger: false });
  await configureApplication(app, config);
  await app.init();
  await adapter.getInstance<FastifyInstance>().ready();
  return { app, jwt: module.get(JwtService) };
}

function testServer(native: FastifyInstance, started: ReturnType<typeof startTestApp>) {
  let jwt: JwtService;
  const ready = started.then((context) => { jwt = context.jwt; return context; });
  return new Proxy(native, {
    get(target, key) {
      if (key === 'jwt') return jwt;
      if (key === 'ready') return () => ready;
      if (key === 'inject') return (options: InjectOptions) => ready.then(() => target.inject(options));
      if (key === 'close') return () => ready.then(({ app }) => app.close());
      return Reflect.get(target, key);
    },
  }) as FastifyInstance & { jwt: JwtService; };
}
