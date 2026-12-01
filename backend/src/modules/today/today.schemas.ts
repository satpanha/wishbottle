import type { Activity, ActivityRow } from '../activities/activities.schemas.js';

export interface TodayRow extends ActivityRow {
  task_title: string; vision_id: string; vision_title: string; bottle_color: string;
}
export interface TodayResult {
  date: string; completedToday: number; totalToday: number;
  items: Array<{ activity: Activity; task: { id: string; title: string; };
    vision: { id: string; title: string; bottleColor: string; }; }>;
}
