import { Controller, Get } from '@nestjs/common';
import { CurrentUser } from '../../common/current-user.decorator.js';
import { TodayService } from './today.service.js';

@Controller('today')
export class TodayController {
  constructor(private readonly today: TodayService) { }

  @Get()
  get(@CurrentUser() user: string) { return this.today.get(user); }
}
