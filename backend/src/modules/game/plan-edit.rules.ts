import { isComplete, type Counts } from './game.rules.js';

export function taskCompletionDate(counts: Counts, previous: string | null, at: string) {
  return isComplete(counts) ? previous ?? at : null;
}
