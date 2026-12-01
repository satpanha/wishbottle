import { existsSync, readFileSync } from 'node:fs';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { AppModule } from '../src/app.module.js';
import { AllExceptionsFilter } from '../src/common/all-exceptions.filter.js';
import { JwtAuthGuard } from '../src/common/jwt-auth.guard.js';
import { QueryValidationInterceptor } from '../src/common/query-validation.interceptor.js';
import { RateLimitGuard } from '../src/common/rate-limit.guard.js';
import { expect, test } from 'vitest';
import { functionSizes, layerViolations, typescriptFiles, unreachableFiles, unusedExports } from './helpers/architecture.js';

const production = typescriptFiles('src');
const tests = typescriptFiles('test');

test('has no source modules unreachable from the application entry point', () => {
  expect(unreachableFiles(production, 'src/main.ts')).toEqual([]);
});

test('has no unused exports across source and tests', () => {
  expect(unusedExports(production, tests)).toEqual([]);
}, 30_000);

test('keeps controllers, services, repositories, configuration, and Nest modules separate', () => {
  expect(layerViolations(production)).toEqual([]);
});

test('keeps all TypeScript functions within 25 lines', () => {
  expect(functionSizes([...production, ...tests]).filter((item) => item.lines > 25)).toEqual([]);
});

test('keeps all TypeScript files within 200 lines', () => {
  const oversized = [...production, ...tests].filter((file) => readFileSync(file, 'utf8').trimEnd().split('\n').length > 200);
  expect(oversized).toEqual([]);
});

test('owns each feature in a Nest module and removes the old route container', () => {
  for (const feature of ['auth', 'users', 'visions', 'activities', 'today', 'planner']) {
    expect(existsSync(`src/modules/${feature}/${feature}.module.ts`)).toBe(true);
  }
  expect(production.filter((file) => file.endsWith('.routes.ts'))).toEqual([]);
  for (const legacy of ['src/app.ts', 'src/container.ts', 'src/plugins/auth.ts', 'src/plugins/errorHandler.ts']) {
    expect(existsSync(legacy)).toBe(false);
  }
});

test('registers auth, throttling, contract errors, and strict queries globally in Nest', () => {
  expect(Reflect.getMetadata('providers', AppModule)).toEqual(expect.arrayContaining([
    { provide: APP_GUARD, useClass: JwtAuthGuard }, { provide: APP_GUARD, useClass: RateLimitGuard },
    { provide: APP_FILTER, useClass: AllExceptionsFilter },
    { provide: APP_INTERCEPTOR, useClass: QueryValidationInterceptor },
  ]));
});
