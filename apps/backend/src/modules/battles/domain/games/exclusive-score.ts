import type { RandomSource } from '../random-source';
import type { ParticipantId } from './game-rules';

/** The points of انفرادة (08 §23.1 step 3, DEC-94 a). Every number is configuration. */
export interface ExclusivePoints {
  exclusive: number;
  clash: number;
  wrong: number;
  readHit: number;
  readMiss: number;
}

/**
 * A name one player wrote, after the server judged it against the picked list. `key` is the entity it named, or
 * the normalized text when it named nobody we know, so two spellings of one player are the same name and two
 * players typing the same wrong text are the same wrong text.
 */
export interface JudgedName {
  participantId: ParticipantId;
  key: string;
  entityId: string | null;
  isInList: boolean;
}

export interface JudgedRead {
  readerId: ParticipantId;
  targetId: ParticipantId;
  key: string;
  entityId: string | null;
}

export type ExclusiveRowKind = 'EXCLUSIVE' | 'CLASH' | 'BURNED' | 'WRONG' | 'READ_HIT' | 'READ_MISS';

export interface ExclusiveRow {
  kind: ExclusiveRowKind;
  entityId: string | null;
  participantIds: ParticipantId[];
  targetId?: ParticipantId;
  points: Record<ParticipantId, number>;
}

export interface ExclusiveScoring {
  rows: ExclusiveRow[];
  points: Record<ParticipantId, number>;
}

const add = (points: Record<ParticipantId, number>, id: ParticipantId, delta: number) => {
  points[id] = (points[id] ?? 0) + delta;
};

const shuffled = <T>(items: readonly T[], random: RandomSource): T[] => {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(random.next() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
};

/**
 * Scores one round's reveal (08 §23.1). Pure: the runner judges the texts first.
 * - A player's own repeated name counts once.
 * - A list name nobody else wrote is an exclusive; one two or more players wrote is a clash for each of them.
 * - A name outside the list is wrong, once per player and name.
 * - A read hits when its target wrote that name (in the list or not). If that name was the target's exclusive, the
 *   exclusive is burned: its points are taken back and its row becomes `BURNED`. A read at a player who is not in
 *   the round (left) misses without a penalty. A read never makes a clash.
 * Rows come in the order the app plays them: list names (shuffled), wrong names, then reads.
 */
export function scoreExclusiveReveal(
  names: readonly JudgedName[],
  reads: readonly JudgedRead[],
  activePlayers: readonly ParticipantId[],
  config: ExclusivePoints,
  random: RandomSource,
): ExclusiveScoring {
  const points: Record<ParticipantId, number> = Object.fromEntries(activePlayers.map((id) => [id, 0]));
  const written = new Map<string, { entityId: string | null; isInList: boolean; writers: ParticipantId[] }>();
  for (const name of names) {
    if (!activePlayers.includes(name.participantId)) continue;
    const entry = written.get(name.key) ?? { entityId: name.entityId, isInList: name.isInList, writers: [] };
    if (!entry.writers.includes(name.participantId)) entry.writers.push(name.participantId);
    written.set(name.key, entry);
  }

  const listRows: ExclusiveRow[] = [];
  const wrongRows: ExclusiveRow[] = [];
  const rowOfExclusive = new Map<string, ExclusiveRow>();
  for (const [key, entry] of written) {
    if (entry.isInList) {
      const isExclusive = entry.writers.length === 1;
      const each = isExclusive ? config.exclusive : config.clash;
      const row: ExclusiveRow = {
        kind: isExclusive ? 'EXCLUSIVE' : 'CLASH',
        entityId: entry.entityId,
        participantIds: [...entry.writers],
        points: Object.fromEntries(entry.writers.map((id) => [id, each])),
      };
      for (const id of entry.writers) add(points, id, each);
      listRows.push(row);
      if (isExclusive) rowOfExclusive.set(key, row);
    } else {
      // One row per writer: -1 each, and the same wrong text from two players is not a clash.
      for (const id of entry.writers) {
        add(points, id, config.wrong);
        wrongRows.push({
          kind: 'WRONG',
          entityId: entry.entityId,
          participantIds: [id],
          points: { [id]: config.wrong },
        });
      }
    }
  }

  const readRows: ExclusiveRow[] = [];
  for (const read of reads) {
    if (!activePlayers.includes(read.readerId)) continue;
    const targetIsHere = activePlayers.includes(read.targetId);
    const entry = written.get(read.key);
    const hit = targetIsHere && entry !== undefined && entry.writers.includes(read.targetId);
    const delta = hit ? config.readHit : targetIsHere ? config.readMiss : 0;
    add(points, read.readerId, delta);
    readRows.push({
      kind: hit ? 'READ_HIT' : 'READ_MISS',
      entityId: read.entityId,
      participantIds: [read.readerId],
      targetId: read.targetId,
      points: { [read.readerId]: delta },
    });
    const burned = hit ? rowOfExclusive.get(read.key) : undefined;
    if (burned && burned.kind === 'EXCLUSIVE') {
      add(points, read.targetId, -config.exclusive);
      burned.kind = 'BURNED';
      burned.points = { [read.targetId]: 0 };
    }
  }
  return { rows: [...shuffled(listRows, random), ...wrongRows, ...readRows], points };
}
