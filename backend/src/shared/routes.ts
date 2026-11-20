import type { FastifyReply, FastifyRequest } from 'fastify';
import { idParams } from './validate.js';

export function requestId(request: FastifyRequest) {
  return idParams.parse(request.params).id;
}

export function deleteHandler(remove: (userId: string, id: string) => void) {
  return async (request: FastifyRequest, reply: FastifyReply) => {
    remove(request.user.id, requestId(request));
    return reply.code(204).send();
  };
}
