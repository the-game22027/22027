/**
 * The pause between rounds and segments (08 §2.5, ADR-0042): the battle waits until every player still in it said
 * «نكمل», never shorter than the old fixed pause, never longer than the deadline. Pure: the engine owns the timers.
 */
export interface ContinueHold {
  nextRoundNo: number;
  /** Before this the next round never starts, so a reveal keeps its time. */
  earliestAt: Date;
  /** At this the next round starts whoever is ready. */
  deadlineAt: Date;
  readyIds: string[];
}

export function openContinueHold(
  nextRoundNo: number,
  readyAtOnceIds: string[],
  now: Date,
  minimumMs: number,
  timeoutMs: number,
): ContinueHold {
  const earliestAt = new Date(now.getTime() + minimumMs);
  const deadlineAt = new Date(Math.max(earliestAt.getTime(), now.getTime() + timeoutMs));
  return { nextRoundNo, earliestAt, deadlineAt, readyIds: [...new Set(readyAtOnceIds)] };
}

/** A player's «نكمل»; a second one changes nothing. */
export function markReadyToContinue(hold: ContinueHold, participantId: string): ContinueHold {
  if (hold.readyIds.includes(participantId)) return hold;
  return { ...hold, readyIds: [...hold.readyIds, participantId] };
}

/**
 * When the next round may start now that `stillInIds` are the players to wait for: null while one of them is not
 * ready, otherwise the later of now and the minimum pause.
 */
export function findContinueReleaseAt(hold: ContinueHold, stillInIds: string[], now: Date): Date | null {
  if (!stillInIds.every((id) => hold.readyIds.includes(id))) return null;
  return new Date(Math.max(now.getTime(), hold.earliestAt.getTime()));
}
