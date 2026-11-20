import { randomUUID } from 'node:crypto';
import type Database from 'better-sqlite3';
import type { AppConfig } from './config.js';
import { openDatabase } from './db.js';
import { ActivitiesRepository } from './modules/activities/activities.repository.js';
import { ActivitiesService } from './modules/activities/activities.service.js';
import { AuthService } from './modules/auth/auth.service.js';
import type { AiPlanner } from './modules/planner/ai-planner.js';
import { MockPlanner } from './modules/planner/mock-planner.js';
import { UsersRepository } from './modules/users/users.repository.js';
import { UsersService } from './modules/users/users.service.js';
import { PlanRepository } from './modules/visions/plan.repository.js';
import { PlanService } from './modules/visions/plan.service.js';
import { VisionsRepository } from './modules/visions/visions.repository.js';
import { VisionsService } from './modules/visions/visions.service.js';
import type { Clock } from './shared/dates.js';
import { OwnershipRepository } from './shared/ownership.repository.js';
import { OwnershipService } from './shared/ownership.service.js';

interface ContainerOptions {
  config: AppConfig; db?: Database.Database; planner?: AiPlanner; clock?: Clock;
}

export function createContainer(options: ContainerOptions) {
  const { config } = options;
  const db = options.db ?? openDatabase(config.databaseFile);
  const clock = options.clock ?? (() => new Date());
  const planner = options.planner ?? new MockPlanner();
  const ownership = new OwnershipService(new OwnershipRepository(db));
  const usersRepository = new UsersRepository(db);
  const users = new UsersService(usersRepository);
  const planRepository = new PlanRepository(db);
  const activitiesRepository = new ActivitiesRepository(db, planRepository);
  const visionsRepository = new VisionsRepository(db, planRepository, activitiesRepository);
  return {
    config, db,
    auth: new AuthService(usersRepository, users, clock, randomUUID, config.bcryptCost), users,
    visions: new VisionsService(visionsRepository, ownership, users, planner, clock, randomUUID),
    plan: new PlanService(planRepository, activitiesRepository, ownership, randomUUID),
    activities: new ActivitiesService(activitiesRepository, ownership, randomUUID),
  };
}

export type Container = ReturnType<typeof createContainer>;
