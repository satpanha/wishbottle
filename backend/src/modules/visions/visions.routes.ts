import type { FastifyInstance } from 'fastify';
import { deleteHandler, requestId } from '../../shared/routes.js';
import { createVision, patchVision } from './visions.schemas.js';
import type { VisionsService } from './visions.service.js';

export function registerVisionsRoutes(app: FastifyInstance, visions: VisionsService) {
  app.post('/visions', async (request, reply) =>
    reply.code(201).send(await visions.create(request.user.id, createVision.parse(request.body))));
  app.get('/visions', async (request) => visions.list(request.user.id));
  app.get('/visions/:id', async (request) => visions.get(request.user.id, requestId(request)));
  app.patch('/visions/:id', async (request) =>
    visions.update(request.user.id, requestId(request), patchVision.parse(request.body)));
  app.delete('/visions/:id', deleteHandler((userId, id) => visions.remove(userId, id)));
}
