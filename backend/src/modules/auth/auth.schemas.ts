import { z } from 'zod';
import { LIMITS } from '../../shared/constants.js';
import { title } from '../../shared/validate.js';

const email = z.string().trim().email().toLowerCase();
export const registerBody = z.object({
  email, password: z.string().min(LIMITS.minPassword), name: title,
}).strict();
export const loginBody = z.object({ email, password: z.string().min(1) }).strict();
export type RegisterInput = z.infer<typeof registerBody>;
export type LoginInput = z.infer<typeof loginBody>;
