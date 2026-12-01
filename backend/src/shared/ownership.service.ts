import { Inject, Injectable } from '@nestjs/common';
import { notFound } from './errors.js';
import { type OwnedEntity, OwnershipRepository } from './ownership.repository.js';

@Injectable()
export class OwnershipService {
  constructor(@Inject(OwnershipRepository) private readonly repository: OwnershipRepository) { }

  requireOwned(entity: OwnedEntity, userId: string, id: string) {
    if (!this.repository.exists(entity, userId, id)) throw notFound();
  }
}
