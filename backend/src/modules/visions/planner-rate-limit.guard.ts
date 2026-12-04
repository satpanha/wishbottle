import { Inject, Injectable, type CanActivate, type ExecutionContext } from '@nestjs/common';
import { InjectThrottlerStorage, ThrottlerException, type ThrottlerStorage } from '@nestjs/throttler';
import { APP_CONFIG } from '../../common/tokens.js';
import type { AuthenticatedRequest } from '../../common/current-user.decorator.js';
import type { AppConfig } from '../../config.js';

@Injectable()
export class PlannerRateLimitGuard implements CanActivate {
  constructor(
    @Inject(APP_CONFIG) private readonly config: AppConfig,
    @InjectThrottlerStorage() private readonly storage: ThrottlerStorage,
  ) { }

  async canActivate(context: ExecutionContext) {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const { aiRequests: limit, aiWindowMs: ttl } = this.config;
    const result = await this.storage.increment(`planner:${request.user.id}`, ttl, limit, ttl, 'planner');
    if (result.isBlocked) throw new ThrottlerException();
    return true;
  }
}
