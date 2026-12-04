import { afterEach, expect, test, vi } from 'vitest';
import { readConfig } from '../src/config.js';
import { ClaudePlanner } from '../src/modules/planner/claude-planner.js';
import { MockPlanner } from '../src/modules/planner/mock-planner.js';
import { createPlanner } from '../src/modules/planner/planner.module.js';
import { PLANNING } from '../src/shared/constants.js';

const mocks = vi.hoisted(() => ({ create: vi.fn(), constructor: vi.fn() }));
vi.mock('@anthropic-ai/sdk', () => ({ default: class {
  messages = { create: mocks.create };
  constructor(options: unknown) { mocks.constructor(options); }
} }));

const defaults = readConfig({ JWT_SECRET: 'factory-test-secret-at-least-thirty-two-characters' });

afterEach(() => { vi.restoreAllMocks(); vi.clearAllMocks(); });

test('uses MockPlanner without a key even when a model is configured', () => {
  expect(createPlanner({ ...defaults, anthropicModel: 'configured-model' })).toBeInstanceOf(MockPlanner);
  expect(mocks.constructor).not.toHaveBeenCalled();
});

test('uses MockPlanner and logs one safe warning if the model is missing', () => {
  const warn = vi.spyOn(console, 'warn').mockImplementation(() => {});
  expect(createPlanner({ ...defaults, anthropicApiKey: 'private-key' })).toBeInstanceOf(MockPlanner);
  expect(warn).toHaveBeenCalledExactlyOnceWith('ANTHROPIC_MODEL is missing; using MockPlanner.');
  expect(mocks.constructor).not.toHaveBeenCalled();
});

test('uses configured model with the SDK timeout, no SDK retries, and SDK logging disabled', async () => {
  const input = { title: 'Learn English', description: '', today: '2026-11-20', targetDate: '2026-12-20', timezone: 'Asia/Phnom_Penh' };
  const expected = await new MockPlanner().generatePlan(input);
  mocks.create.mockResolvedValue({ content: [{ type: 'text', text: JSON.stringify(expected) }] });
  const planner = createPlanner({ ...defaults, anthropicApiKey: 'private-key', anthropicModel: 'configured-model' });
  expect(planner).toBeInstanceOf(ClaudePlanner);
  expect(await planner.generatePlan(input)).toEqual(expected);
  expect(mocks.constructor).toHaveBeenCalledWith({ apiKey: 'private-key', baseURL: 'https://api.anthropic.com',
    timeout: PLANNING.timeoutMs, maxRetries: 0, logLevel: 'off' });
  expect(mocks.create).toHaveBeenCalledWith(expect.objectContaining({ model: 'configured-model',
    system: expect.stringContaining('JSON object only'), messages: [{ role: 'user', content: expect.any(String) }] }),
  { signal: expect.any(AbortSignal) });
});
