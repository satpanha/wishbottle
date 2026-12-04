import { Writable } from 'node:stream';
import Fastify from 'fastify';
import { expect, test } from 'vitest';
import { readConfig } from '../src/config.js';
import { loggerOptions } from '../src/plugins/security.js';

const secret = 'logger-test-secret-more-than-thirty-two-characters';

test('redacts API credentials, prompts, outputs, and request bodies from structured logs', async () => {
  const lines: string[] = [];
  const stream = new Writable({ write(chunk, _encoding, callback) { lines.push(String(chunk)); callback(); } });
  const options = loggerOptions(readConfig({ JWT_SECRET: secret }));
  expect(options).not.toBe(false);
  const server = Fastify({ logger: { ...options || {}, stream } });
  server.log.info({ apiKey: 'private-key', anthropicApiKey: 'private-key', ANTHROPIC_API_KEY: 'private-key',
    prompt: 'private-prompt', messages: ['private-prompt'], system: 'private-prompt', modelOutput: 'private-output',
    req: { headers: { authorization: 'private-token', 'x-api-key': 'private-key' }, body: { title: 'private-title' } },
    body: { description: 'private-description' }, headers: { 'x-api-key': 'private-key' },
  }, 'Planner diagnostic');
  await server.close();
  const output = lines.join('');
  expect(output).toContain('Planner diagnostic');
  for (const value of ['private-key', 'private-token', 'private-prompt', 'private-output', 'private-title', 'private-description']) {
    expect(output).not.toContain(value);
  }
});
