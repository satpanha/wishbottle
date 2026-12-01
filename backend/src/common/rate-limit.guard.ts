import type { FastifyRequest } from 'fastify';
import { Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';

@Injectable()
export class RateLimitGuard extends ThrottlerGuard {
  protected generateKey(context: Parameters<ThrottlerGuard['canActivate']>[0], tracker: string, name: string) {
    const route = context.switchToHttp().getRequest<FastifyRequest>().routeOptions.url;
    const scope = route?.startsWith('/auth/') ? 'auth' : 'global';
    return `${name}:${scope}:${tracker}`;
  }
}
