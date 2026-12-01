import { Param } from '@nestjs/common';
import { idParams } from '../shared/validate.js';
import { ZodValidationPipe } from './zod-validation.pipe.js';

export const ValidatedId = () => Param(new ZodValidationPipe(idParams));
export type IdParams = { id: string; };
