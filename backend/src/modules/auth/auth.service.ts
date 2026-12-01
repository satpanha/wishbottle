import { Inject, Injectable } from '@nestjs/common';
import { BCRYPT_COST, CLOCK, ID_GENERATOR } from '../../common/tokens.js';
import { createHash } from 'node:crypto';
import bcrypt from 'bcryptjs';
import type { Clock } from '../../shared/dates.js';
import { AppError, ERROR_CODES } from '../../shared/errors.js';
import { UsersRepository } from '../users/users.repository.js';
import { UsersService } from '../users/users.service.js';
import { toUser } from '../users/users.mapper.js';
import type { LoginInput, RegisterInput } from './auth.schemas.js';

// Keep the existing bcrypt prehash format so stored passwords remain valid.
function passwordInput(password: string) {
  return createHash('sha256').update(password).digest('base64');
}

@Injectable()
export class AuthService {
  constructor(
    @Inject(UsersRepository) private readonly repository: UsersRepository,
    @Inject(UsersService) private readonly users: UsersService,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(ID_GENERATOR) private readonly id: () => string,
    @Inject(BCRYPT_COST) private readonly cost: number,
  ) { }

  async register(input: RegisterInput) {
    const id = this.id();
    const passwordHash = await bcrypt.hash(passwordInput(input.password), this.cost);
    const inserted = this.repository.insert({ ...input, id, passwordHash, createdAt: this.clock().toISOString() });
    if (!inserted) throw new AppError(409, ERROR_CODES.duplicateEmail, 'An account with this email already exists.');
    return this.users.get(id);
  }

  async login(input: LoginInput) {
    const row = this.repository.findByEmail(input.email);
    if (!row || !await bcrypt.compare(passwordInput(input.password), row.password_hash)) {
      throw new AppError(401, ERROR_CODES.credentials, 'Email or password is incorrect.');
    }
    return toUser(row);
  }
}
