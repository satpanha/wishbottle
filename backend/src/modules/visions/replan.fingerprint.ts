import { createHash } from 'node:crypto';
import type { PlanRows, VisionRow } from './visions.rows.js';

function byId<T extends { id: string; }>(rows: T[]) {
  return [...rows].sort((left, right) => left.id.localeCompare(right.id));
}

export function replanFingerprint(vision: VisionRow | undefined, rows: PlanRows) {
  const snapshot = {
    vision, missions: byId(rows.missions), tasks: byId(rows.tasks), activities: byId(rows.activities),
  };
  return createHash('sha256').update(JSON.stringify(snapshot)).digest('hex');
}
