import { Injectable, type CanActivate, type ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import { UsersService } from '../modules/users/users.service.js';
import { unauthorized } from '../shared/errors.js';
import { idParams } from '../shared/validate.js';
import type { AuthenticatedRequest } from './current-user.decorator.js';
import { PUBLIC_ROUTE } from './public.decorator.js';

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly reflector: Reflector, private readonly jwt: JwtService, private readonly users: UsersService) { }

  async canActivate(context: ExecutionContext) {
    if (this.reflector.getAllAndOverride<boolean>(PUBLIC_ROUTE, [context.getHandler(), context.getClass()])) return true;
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const match = /^Bearer (\S+)$/i.exec(request.headers.authorization ?? '');
    if (!match) throw unauthorized();
    let claims: unknown;
    try { claims = await this.jwt.verifyAsync(match[1]); }
    catch { throw unauthorized(); }
    const parsed = idParams.safeParse({ id: (claims as { id?: unknown; } | null)?.id });
    if (!parsed.success || !this.users.isRegistered(parsed.data.id)) throw unauthorized();
    request.user = parsed.data;
    return true;
  }
}
