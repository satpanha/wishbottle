import { Module } from '@nestjs/common';
import { AI_PLANNER } from '../../common/tokens.js';
import { MockPlanner } from './mock-planner.js';

@Module({ providers: [{ provide: AI_PLANNER, useFactory: () => new MockPlanner() }], exports: [AI_PLANNER] })
export class PlannerModule { }
