import { Inject, Injectable } from '@nestjs/common';
import { BADGES } from '../../shared/constants.js';
import { reflectionBadges } from '../game/badge.rules.js';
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

  awardBadges(userId: string, codes: Array<keyof typeof BADGES>, at: string) {
    return codes.filter((code) => this.repository.awardBadge(userId, code, at))
      .map((code) => ({ code, title: BADGES[code] }));
  }

  awardReflectionBadge(userId: string, at: string) {
    this.awardBadges(userId, reflectionBadges(this.repository.reflectionCount(userId)), at);
  }

  isRegistered(id: string) {
    return this.repository.findById(id) !== undefined;
  }
}
