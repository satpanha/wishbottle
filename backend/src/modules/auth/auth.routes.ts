import type { FastifyInstance } from 'fastify';
import { DEFAULTS } from '../../shared/constants.js';
import { loginBody, registerBody } from './auth.schemas.js';
import type { AuthService } from './auth.service.js';

export function registerAuthRoutes(app: FastifyInstance, auth: AuthService) {
  const config = { rateLimit: { max: DEFAULTS.authRequests, timeWindow: DEFAULTS.rateWindow } };
  app.post('/auth/register', { config }, async (request, reply) => {
    const user = await auth.register(registerBody.parse(request.body));
    return reply.code(201).send({ token: await reply.jwtSign({ id: user.id }), user });
  });
  app.post('/auth/login', { config }, async (request, reply) => {
    const user = await auth.login(loginBody.parse(request.body));
    return { token: await reply.jwtSign({ id: user.id }), user };
  });
}
