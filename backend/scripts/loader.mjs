import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { transform } from '@swc/core';

const { compilerOptions } = JSON.parse(await readFile(new URL('../tsconfig.json', import.meta.url), 'utf8'));

export function resolve(specifier, context, nextResolve) {
  const source = context.parentURL?.endsWith('.ts') && specifier.startsWith('.') && specifier.endsWith('.js')
    ? specifier.replace(/\.js$/, '.ts') : specifier;
  return nextResolve(source, context);
}

export async function load(url, context, nextLoad) {
  if (!url.endsWith('.ts')) return nextLoad(url, context);
  const result = await transform(await readFile(new URL(url), 'utf8'), {
    filename: fileURLToPath(url), sourceMaps: 'inline',
    jsc: {
      target: compilerOptions.target.toLowerCase(),
      parser: { syntax: 'typescript', decorators: compilerOptions.experimentalDecorators },
      transform: { legacyDecorator: compilerOptions.experimentalDecorators, decoratorMetadata: compilerOptions.emitDecoratorMetadata },
    },
    module: { type: 'es6' },
  });
  return { format: 'module', source: result.code, shortCircuit: true };
}
