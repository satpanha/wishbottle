import Fastify, { type FastifyInstance } from 'fastify';
import type { Container } from './container.js';
import { registerActivitiesRoutes } from './modules/activities/activities.routes.js';
import { registerAuthRoutes } from './modules/auth/auth.routes.js';
import { registerUsersRoutes } from './modules/users/users.routes.js';
import { registerPlanRoutes } from './modules/visions/plan.routes.js';
import { registerVisionsRoutes } from './modules/visions/visions.routes.js';
import { registerAuthentication } from './plugins/auth.js';
import { registerErrorHandler } from './plugins/errorHandler.js';
import { loggerOptions, registerSecurity } from './plugins/security.js';
import { LIMITS } from './shared/constants.js';

function registerHttpRoutes(app: FastifyInstance, container: Container) {
  registerAuthentication(app, container.users, container.config);
  registerAuthRoutes(app, container.auth);
  registerUsersRoutes(app, container.users);
  registerVisionsRoutes(app, container.visions);
  registerPlanRoutes(app, container.plan);
  registerActivitiesRoutes(app, container.activities);
  app.get('/health', async () => ({ ok: true }));
}

export function buildApp(container: Container) {
  const app = Fastify({ bodyLimit: LIMITS.bodyBytes, logger: loggerOptions(container.config) });
  registerSecurity(app, container.config);
  registerErrorHandler(app);
  app.after((error) => {
    if (error) throw error;
    registerHttpRoutes(app, container);
  });
  app.addHook('onClose', async () => { container.db.close(); });
  return app;
}
