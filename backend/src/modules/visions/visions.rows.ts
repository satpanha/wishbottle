import type { ActivityRow } from '../activities/activities.schemas.js';
import type { VisionSummary } from './visions.schemas.js';

export interface VisionRow {
  id: string; user_id: string; title: string; description: string; target_date: string;
  status: VisionSummary['status']; feasibility_score: number; feasibility_note: string;
  suggested_target_date: string | null; bottle_color: string; completed_at: string | null; created_at: string;
}
export interface MissionRow {
  id: string; vision_id: string; title: string; description: string; position: number;
  start_date: string; end_date: string;
}
export interface TaskRow {
  id: string; mission_id: string; title: string; description: string; position: number;
  due_date: string; completed_at: string | null;
}
export interface PlanRows { missions: MissionRow[]; tasks: TaskRow[]; activities: ActivityRow[]; }
