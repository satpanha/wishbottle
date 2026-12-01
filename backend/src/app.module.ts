import { Module } from '@nestjs/common';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { ThrottlerModule } from '@nestjs/throttler';
import { ConfigModule } from './config/config.module.js';
import { DatabaseModule } from './database/database.module.js';
import { AllExceptionsFilter } from './common/all-exceptions.filter.js';
import { JwtAuthGuard } from './common/jwt-auth.guard.js';
import { QueryValidationInterceptor } from './common/query-validation.interceptor.js';
import { RateLimitGuard } from './common/rate-limit.guard.js';
import { HealthController } from './health.controller.js';
import { ActivitiesModule } from './modules/activities/activities.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { PlannerModule } from './modules/planner/planner.module.js';
import { TodayModule } from './modules/today/today.module.js';
import { UsersModule } from './modules/users/users.module.js';
import { VisionsModule } from './modules/visions/visions.module.js';
import { DEFAULTS } from './shared/constants.js';

@Module({
  imports: [ConfigModule, DatabaseModule, AuthModule, UsersModule, VisionsModule, ActivitiesModule, TodayModule, PlannerModule,
    ThrottlerModule.forRoot([{ ttl: DEFAULTS.rateWindowMs, limit: DEFAULTS.globalRequests }])],
  controllers: [HealthController],
  providers: [
    { provide: APP_GUARD, useClass: RateLimitGuard }, { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_FILTER, useClass: AllExceptionsFilter }, { provide: APP_INTERCEPTOR, useClass: QueryValidationInterceptor },
  ],
})
export class AppModule { }
