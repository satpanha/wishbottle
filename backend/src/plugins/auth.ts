import jwt from '@fastify/jwt';
import type { FastifyInstance, FastifyRequest } from 'fastify';
import type { AppConfig } from '../config.js';
import type { UsersService } from '../modules/users/users.service.js';
import { DEFAULTS } from '../shared/constants.js';
import { unauthorized } from '../shared/errors.js';
import { idParams } from '../shared/validate.js';

declare module '@fastify/jwt' {
  interface FastifyJWT { payload: { id: string; }; user: { id: string; }; }
}

async function authenticate(request: FastifyRequest, users: UsersService) {
  try { await request.jwtVerify(); } catch { throw unauthorized(); }
  if (!idParams.safeParse({ id: request.user?.id }).success || !users.isRegistered(request.user.id)) throw unauthorized();
}

export function registerAuthentication(app: FastifyInstance, users: UsersService, config: AppConfig) {
  app.register(jwt, { secret: config.jwtSecret, sign: { expiresIn: DEFAULTS.tokenExpiry } });
  app.addHook('onRequest', async (request) => {
    const path = request.routeOptions.url;
    if (path === '/health' || path?.startsWith('/auth/')) return;
    await authenticate(request, users);
  });
}
