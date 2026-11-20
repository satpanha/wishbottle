import { notFound } from './errors.js';
import type { OwnedEntity, OwnershipRepository } from './ownership.repository.js';

export class OwnershipService {
  constructor(private readonly repository: OwnershipRepository) { }

  requireOwned(entity: OwnedEntity, userId: string, id: string) {
    if (!this.repository.exists(entity, userId, id)) throw notFound();
  }
}
