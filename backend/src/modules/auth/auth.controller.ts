import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Throttle } from '@nestjs/throttler';
import { Public } from '../../common/public.decorator.js';
import { ZodValidationPipe } from '../../common/zod-validation.pipe.js';
import { DEFAULTS } from '../../shared/constants.js';
import { loginBody, registerBody, type LoginInput, type RegisterInput } from './auth.schemas.js';
import { AuthService } from './auth.service.js';

@Public()
@Throttle({ default: { limit: DEFAULTS.authRequests, ttl: DEFAULTS.rateWindowMs } })
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService, private readonly jwt: JwtService) { }

  @Post('register')
  async register(@Body(new ZodValidationPipe(registerBody)) input: RegisterInput) {
    const user = await this.auth.register(input);
    return { token: await this.jwt.signAsync({ id: user.id }), user };
  }

  @Post('login')
  @HttpCode(200)
  async login(@Body(new ZodValidationPipe(loginBody)) input: LoginInput) {
    const user = await this.auth.login(input);
    return { token: await this.jwt.signAsync({ id: user.id }), user };
  }
}
