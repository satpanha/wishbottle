import type { FastifyInstance } from 'fastify';
import { deleteHandler, requestId } from '../../shared/routes.js';
import { createActivity, patchActivity } from './activities.schemas.js';
import type { ActivitiesService } from './activities.service.js';

export function registerActivitiesRoutes(app: FastifyInstance, activities: ActivitiesService) {
  app.post('/tasks/:id/activities', async (request, reply) => reply.code(201).send(
    activities.add(request.user.id, requestId(request), createActivity.parse(request.body)),
  ));
  app.patch('/activities/:id', async (request) =>
    activities.update(request.user.id, requestId(request), patchActivity.parse(request.body)));
  app.delete('/activities/:id', deleteHandler((userId, id) => activities.remove(userId, id)));
}
