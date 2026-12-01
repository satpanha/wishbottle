import { Module } from '@nestjs/common';
import { CommonModule } from '../../common/common.module.js';
import { UsersModule } from '../users/users.module.js';
import { TodayController } from './today.controller.js';
import { TodayRepository } from './today.repository.js';
import { TodayService } from './today.service.js';

@Module({ imports: [CommonModule, UsersModule], controllers: [TodayController], providers: [TodayRepository, TodayService] })
export class TodayModule { }
