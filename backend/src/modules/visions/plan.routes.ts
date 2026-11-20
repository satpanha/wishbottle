import type { FastifyInstance } from 'fastify';
import { deleteHandler, requestId } from '../../shared/routes.js';
import { createTask, patchMission, patchTask } from './visions.schemas.js';
import type { PlanService } from './plan.service.js';

export function registerPlanRoutes(app: FastifyInstance, plan: PlanService) {
  app.patch('/missions/:id', async (request) =>
    plan.updateMission(request.user.id, requestId(request), patchMission.parse(request.body)));
  app.post('/missions/:id/tasks', async (request, reply) => reply.code(201).send(
    plan.addTask(request.user.id, requestId(request), createTask.parse(request.body)),
  ));
  app.patch('/tasks/:id', async (request) =>
    plan.updateTask(request.user.id, requestId(request), patchTask.parse(request.body)));
  app.delete('/missions/:id', deleteHandler((userId, id) => plan.removeMission(userId, id)));
  app.delete('/tasks/:id', deleteHandler((userId, id) => plan.removeTask(userId, id)));
}
