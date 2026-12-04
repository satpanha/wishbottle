import Anthropic from '@anthropic-ai/sdk';
import { Module } from '@nestjs/common';
import { AI_PLANNER, APP_CONFIG } from '../../common/tokens.js';
import type { AppConfig } from '../../config.js';
import { PLANNING } from '../../shared/constants.js';
import { ClaudePlanner } from './claude-planner.js';
import { MockPlanner } from './mock-planner.js';
import { plannerSystemPrompt, plannerUserData } from './planner.prompt.js';

export function createPlanner(config: AppConfig) {
  const fallback = new MockPlanner();
  if (!config.anthropicApiKey) return fallback;
  if (!config.anthropicModel) {
    console.warn('ANTHROPIC_MODEL is missing; using MockPlanner.');
    return fallback;
  }
  const model = config.anthropicModel;
  const client = new Anthropic({
    apiKey: config.anthropicApiKey, baseURL: 'https://api.anthropic.com',
    timeout: PLANNING.timeoutMs, maxRetries: 0, logLevel: 'off',
  });
  return new ClaudePlanner(async (input, signal) => {
    const message = await client.messages.create({
      model, max_tokens: PLANNING.maxTokens, system: plannerSystemPrompt,
      messages: [{ role: 'user', content: plannerUserData(input) }],
    }, { signal });
    return message.content.filter((block) => block.type === 'text').map((block) => block.text).join('');
  }, fallback);
}

@Module({
  providers: [{ provide: AI_PLANNER, inject: [APP_CONFIG], useFactory: createPlanner }], exports: [AI_PLANNER],
})
export class PlannerModule { }
