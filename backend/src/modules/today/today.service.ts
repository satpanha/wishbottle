import { Inject, Injectable } from '@nestjs/common';
import { CLOCK } from '../../common/tokens.js';
import { todayInTimezone, type Clock } from '../../shared/dates.js';
import { UsersService } from '../users/users.service.js';
import { toTodayItem } from './today.mapper.js';
import { TodayRepository } from './today.repository.js';
import type { TodayResult } from './today.schemas.js';

@Injectable()
export class TodayService {
  constructor(
    @Inject(TodayRepository) private readonly repository: TodayRepository,
    @Inject(UsersService) private readonly users: UsersService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) { }

  get(userId: string): TodayResult {
    const { timezone } = this.users.get(userId);
    const date = todayInTimezone(timezone, this.clock());
    const items = this.repository.incomplete(userId, date).map(toTodayItem);
    const completedToday = this.repository.completed(userId).filter((row) =>
      todayInTimezone(timezone, new Date(row.completed_at)) === date).length;
    return { date, completedToday, totalToday: items.length + completedToday, items };
  }
}
