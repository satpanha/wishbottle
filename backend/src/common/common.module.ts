import { randomUUID } from 'node:crypto';
import { Module } from '@nestjs/common';
import { OwnershipRepository } from '../shared/ownership.repository.js';
import { OwnershipService } from '../shared/ownership.service.js';
import { CLOCK, ID_GENERATOR, RANDOM } from './tokens.js';

@Module({
  providers: [
    OwnershipRepository, OwnershipService,
    { provide: CLOCK, useValue: () => new Date() },
    { provide: ID_GENERATOR, useValue: randomUUID },
    { provide: RANDOM, useValue: (messages: readonly string[]) => messages[Math.floor(Math.random() * messages.length)] },
  ],
  exports: [OwnershipService, CLOCK, ID_GENERATOR, RANDOM],
})
export class CommonModule { }
