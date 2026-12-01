import { Inject, Injectable } from '@nestjs/common';
import { notFound } from '../../shared/errors.js';
import type { GameProgress } from '../game/game.rules.js';
import { toUser } from './users.mapper.js';
import { UsersRepository } from './users.repository.js';
import type { ProfileInput } from './users.schemas.js';

@Injectable()
export class UsersService {
  constructor(@Inject(UsersRepository) private readonly repository: UsersRepository) { }

  get(id: string) {
    const user = this.repository.findById(id);
    if (!user) throw notFound();
    return toUser(user);
  }

  update(id: string, input: ProfileInput) {
    this.repository.update(id, input);
    return this.get(id);
  }

  updateProgress(id: string, progress: GameProgress) {
    this.repository.updateProgress(id, progress);
  }

  isRegistered(id: string) {
    return this.repository.findById(id) !== undefined;
  }
}
