import { readFileSync } from 'node:fs';
import { expect, test } from 'vitest';
import { functionSizes, layerViolations, typescriptFiles, unreachableFiles, unusedExports } from './helpers/architecture.js';

const production = typescriptFiles('src');
const tests = typescriptFiles('test');

test('has no source modules unreachable from the application entry point', () => {
  expect(unreachableFiles(production, 'src/index.ts')).toEqual([]);
});

test('has no unused exports across source and tests', () => {
  expect(unusedExports(production, tests)).toEqual([]);
}, 30_000);

test('keeps routes, services, repositories, configuration, and composition separate', () => {
  expect(layerViolations(production)).toEqual([]);
});

test('keeps all TypeScript functions within 25 lines', () => {
  expect(functionSizes([...production, ...tests]).filter((item) => item.lines > 25)).toEqual([]);
});

test('keeps all TypeScript files within 200 lines', () => {
  const oversized = [...production, ...tests].filter((file) => readFileSync(file, 'utf8').trimEnd().split('\n').length > 200);
  expect(oversized).toEqual([]);
});
