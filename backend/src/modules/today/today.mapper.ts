import { toActivity } from '../activities/activities.mapper.js';
import type { TodayRow } from './today.schemas.js';

export function toTodayItem(row: TodayRow) {
  return { activity: toActivity(row), task: { id: row.task_id, title: row.task_title },
    vision: { id: row.vision_id, title: row.vision_title, bottleColor: row.bottle_color } };
}
