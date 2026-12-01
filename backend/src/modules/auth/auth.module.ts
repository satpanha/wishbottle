import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import type { AppConfig } from '../../config.js';
import { CommonModule } from '../../common/common.module.js';
import { APP_CONFIG } from '../../common/tokens.js';
import { DEFAULTS } from '../../shared/constants.js';
import { UsersModule } from '../users/users.module.js';
import { AuthController } from './auth.controller.js';
import { AuthService } from './auth.service.js';

@Module({
  imports: [CommonModule, UsersModule, JwtModule.registerAsync({
    inject: [APP_CONFIG],
    useFactory: (config: AppConfig) => ({ secret: config.jwtSecret, signOptions: { expiresIn: DEFAULTS.tokenExpiry } }),
  })],
  controllers: [AuthController], providers: [AuthService], exports: [JwtModule],
})
export class AuthModule { }
