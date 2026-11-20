import { notFound } from '../../shared/errors.js';
import { toUser } from './users.mapper.js';
import type { UsersRepository } from './users.repository.js';
import type { ProfileInput } from './users.schemas.js';

export class UsersService {
  constructor(private readonly repository: UsersRepository) { }

  get(id: string) {
    const user = this.repository.findById(id);
    if (!user) throw notFound();
    return toUser(user);
  }

  update(id: string, input: ProfileInput) {
    this.repository.update(id, input);
    return this.get(id);
  }

  isRegistered(id: string) {
    return this.repository.findById(id) !== undefined;
  }
}
