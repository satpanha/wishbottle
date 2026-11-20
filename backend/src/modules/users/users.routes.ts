import type { FastifyInstance } from 'fastify';
import { profileBody } from './users.schemas.js';
import type { UsersService } from './users.service.js';

export function registerUsersRoutes(app: FastifyInstance, users: UsersService) {
  app.get('/me', async (request) => users.get(request.user.id));
  app.patch('/me', async (request) => users.update(request.user.id, profileBody.parse(request.body)));
}
