import { Body, Controller, Get, Patch } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { profileBody, type ProfileInput } from './users.schemas.js';
import { UsersService } from './users.service.js';

@Controller('me')
export class UsersController {
  constructor(private readonly users: UsersService) { }

  @Get()
  get(@CurrentUser() userId: string) { return this.users.get(userId); }

  @Patch()
  update(@CurrentUser() userId: string, @Body(new ZodValidationPipe(profileBody)) input: ProfileInput) {
    return this.users.update(userId, input);
  }
}
