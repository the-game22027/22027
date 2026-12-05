import {
  type Effect,
  type JudgedAnswer,
  type ParticipantId,
  type Rejection,
  reject,
  type RoundAction,
  type RoundResult,
  type RulesStep,
} from './game-rules';

export interface SiegeCellCoord {
  row: number;
  col: number;
}

/** `'OPEN'` while open, `participantId` when closed by the mover who left it, or `null` when burnt (08 §25.2). */
export const SIEGE_CELL_OPEN = 'OPEN';
export type SiegeCellOwner = ParticipantId | null;

export type SiegeMissReason = 'WRONG' | 'PLAYER_ALREADY_USED' | 'TIMEOUT';

export type SiegeOutcome = 'TRAPPED' | 'MAX_TURNS' | 'FORFEIT';

/** Pure rules config for `SIEGE` (08 §25.8, DEC-100). Every number comes from battle config. */
export interface SiegeConfig {
  turnMs: number;
  maxTurns: number;
  latencyGraceMs: number;
  showWrongAnswers: boolean;
  points: { roundWin: number; roundDraw: number };
}

export interface SiegeRoundState {
  roundNo: number;
  size: number;
  participants: ParticipantId[];
  /** Length `size * size`, indexed by `row * size + col`. */
  closedBy: SiegeCellOwner[];
  positions: Record<ParticipantId, SiegeCellCoord>;
  paths: Record<ParticipantId, SiegeCellCoord[]>;
  /** Battle-wide used players by catalog entity id (carried across boards via `carryOver`). */
  usedPlayers: string[];
  phase: 'PLAYING' | 'CLOSED';
  turnOf: ParticipantId;
  turnNo: number;
  turnDeadlineAt: Date;
  points: Record<ParticipantId, number>;
  outcome: SiegeOutcome | null;
  trappedId: ParticipantId | null;
}

export type SiegeEvent =
  | {
      type: 'ROUND_STARTED';
      roundNo: number;
      positions: Record<ParticipantId, SiegeCellCoord>;
      firstMoverId: ParticipantId;
    }
  | {
      type: 'TURN';
      roundNo: number;
      turnNo: number;
      participantId: ParticipantId;
      turnDeadlineAt: Date;
      reachable: SiegeCellCoord[];
    }
  | {
      type: 'MOVED';
      roundNo: number;
      turnNo: number;
      participantId: ParticipantId;
      from: SiegeCellCoord;
      to: SiegeCellCoord;
      entityId: string;
    }
  | {
      type: 'MISSED';
      roundNo: number;
      turnNo: number;
      participantId: ParticipantId;
      cell: SiegeCellCoord;
      reason: SiegeMissReason;
      /** Raw typed text (human wrong answer only) when `showWrongAnswers` is on. */
      text?: string;
      /** Entity id of the already-used player when `reason === 'PLAYER_ALREADY_USED'`. */
      usedEntityId: string | null;
      /** Entity id of a wrong named player (e.g. bot decoy) when `showWrongAnswers` is on. */
      wrongEntityId: string | null;
    };

/** A move's answer names a player, or nobody when typed text matched none (08 §5.3). */
export type SiegeMoveAnswer = Exclude<JudgedAnswer, { number: number }>;

export interface SiegeMoveCommand {
  type: 'SIEGE_MOVE';
  cell: SiegeCellCoord;
  answer: SiegeMoveAnswer;
  verdict: 'CORRECT' | 'WRONG';
}

export const SIEGE_TURN_TIMER = 'turn';

/** Picks which reachable cell burns on a turn timeout (injected from seeded random source). */
export type SiegeTimeoutChooser = (reachable: readonly SiegeCellCoord[]) => SiegeCellCoord;

type Step = RulesStep<SiegeRoundState, SiegeEvent>;

const ORTHOGONAL_DELTAS: readonly (readonly [number, number])[] = [
  [-1, 0],
  [0, -1],
  [0, 1],
  [1, 0],
];

export function siegeCellIndex(size: number, cell: SiegeCellCoord): number {
  return cell.row * size + cell.col;
}

export function isSameCell(a: SiegeCellCoord, b: SiegeCellCoord): boolean {
  return a.row === b.row && a.col === b.col;
}

/** Open orthogonal neighbours of `participantId`'s current piece, excluding closed cells and the rival's piece. */
export function findReachableCells(
  size: number,
  closedBy: readonly SiegeCellOwner[],
  positions: Readonly<Record<ParticipantId, SiegeCellCoord>>,
  participantId: ParticipantId,
): SiegeCellCoord[] {
  const from = positions[participantId];
  if (!from) return [];
  const occupiedByOther = Object.entries(positions)
    .filter(([id]) => id !== participantId)
    .map(([, pos]) => pos);
  const reachable: SiegeCellCoord[] = [];
  for (const [dr, dc] of ORTHOGONAL_DELTAS) {
    const row = from.row + dr;
    const col = from.col + dc;
    if (row < 0 || row >= size || col < 0 || col >= size) continue;
    if (closedBy[row * size + col] !== 'OPEN') continue;
    if (occupiedByOther.some((other) => other.row === row && other.col === col)) continue;
    reachable.push({ row, col });
  }
  return reachable;
}

/**
 * الحصار (`SIEGE`, 08 §25): 1v1 shrinking board on a `size × size` grid. Every turn closes exactly one cell
 * (either the cell the mover left on a right move, or the target / timeout cell on a miss), so the board
 * always ends once a player starts a turn with 0 reachable cells. Pure: no I/O, clock passed in.
 */
export class SiegeRules {
  constructor(
    private readonly config: SiegeConfig,
    private readonly pickTimeoutCell: SiegeTimeoutChooser = (reachable) => reachable[0],
  ) {}

  startRound(
    roundNo: number,
    size: number,
    participants: readonly ParticipantId[],
    firstMoverId: ParticipantId,
    usedPlayers: readonly string[],
    now: Date,
  ): Step {
    const otherId = participants.find((id) => id !== firstMoverId) ?? firstMoverId;
    const startFirst: SiegeCellCoord = { row: size - 1, col: size - 1 };
    const startOther: SiegeCellCoord = { row: 0, col: 0 };
    const positions: Record<ParticipantId, SiegeCellCoord> = {
      [firstMoverId]: startFirst,
      [otherId]: startOther,
    };
    const paths: Record<ParticipantId, SiegeCellCoord[]> = {
      [firstMoverId]: [startFirst],
      [otherId]: [startOther],
    };
    const state: SiegeRoundState = {
      roundNo,
      size,
      participants: [...participants],
      closedBy: Array.from({ length: size * size }, () => 'OPEN'),
      positions,
      paths,
      usedPlayers: [...usedPlayers],
      phase: 'PLAYING',
      turnOf: firstMoverId,
      turnNo: 0,
      turnDeadlineAt: now,
      points: {},
      outcome: null,
      trappedId: null,
    };
    const started: Effect<SiegeEvent> = {
      type: 'EMIT',
      event: {
        type: 'ROUND_STARTED',
        roundNo,
        positions: clonePositions(positions),
        firstMoverId,
      },
    };
    const firstTurn = this.beginTurn(state, firstMoverId, now);
    return { state: firstTurn.state, effects: [started, ...firstTurn.effects] };
  }

  /**
   * Checks turn ownership and cell reachability before empty-answer and deadline checks (08 §25.2 step 3):
   * 1. `ROUND_CLOSED` / `PARTICIPANT_FORFEITED` / `NOT_YOUR_TURN`
   * 2. `CELL_NOT_REACHABLE` (out of bounds, non-orthogonal, closed, or holding a piece)
   */
  findPreMoveRejection(state: SiegeRoundState, from: ParticipantId, cell: SiegeCellCoord): Rejection | null {
    if (state.phase === 'CLOSED') return reject('ROUND_CLOSED');
    if (!state.participants.includes(from)) return reject('PARTICIPANT_FORFEITED');
    if (state.turnOf !== from) return reject('NOT_YOUR_TURN');
    if (!Number.isInteger(cell.row) || !Number.isInteger(cell.col)) return reject('CELL_NOT_REACHABLE');
    const reachable = findReachableCells(state.size, state.closedBy, state.positions, from);
    if (!reachable.some((candidate) => isSameCell(candidate, cell))) return reject('CELL_NOT_REACHABLE');
    return null;
  }

  /** Step 4 of the refusal order: after `EMPTY_ANSWER`, refuse moves past `turnDeadlineAt + latencyGraceMs`. */
  findDeadlineRejection(state: SiegeRoundState, receivedAt: Date): Rejection | null {
    if (receivedAt.getTime() > state.turnDeadlineAt.getTime() + this.config.latencyGraceMs) {
      return reject('ANSWER_WINDOW_CLOSED');
    }
    return null;
  }

  handleCommand(state: SiegeRoundState, from: ParticipantId, command: SiegeMoveCommand, now: Date): Step | Rejection {
    const pre = this.findPreMoveRejection(state, from, command.cell);
    if (pre) return pre;
    const deadline = this.findDeadlineRejection(state, now);
    if (deadline) return deadline;

    const targetIndex = siegeCellIndex(state.size, command.cell);
    if (command.verdict === 'CORRECT' && command.answer.entityId !== null) {
      if (state.usedPlayers.includes(command.answer.entityId)) {
        return this.burnTarget(state, from, command.cell, targetIndex, command.answer, 'PLAYER_ALREADY_USED', now);
      }
      return this.move(
        state,
        from,
        command.cell,
        targetIndex,
        { ...command.answer, entityId: command.answer.entityId },
        now,
      );
    }
    return this.burnTarget(state, from, command.cell, targetIndex, command.answer, 'WRONG', now);
  }

  handleTimer(state: SiegeRoundState, timer: string, now: Date): Step {
    if (timer !== SIEGE_TURN_TIMER || state.phase !== 'PLAYING') return { state, effects: [] };
    const holder = state.turnOf;
    const reachable = findReachableCells(state.size, state.closedBy, state.positions, holder);
    if (reachable.length === 0) {
      const winner = otherParticipant(state, holder);
      const points = winner ? addPoints(state.points, winner, this.config.points.roundWin) : state.points;
      return this.closeRound(state, winner, 'TRAPPED', 'TRAPPED', holder, points);
    }
    const burntCell = this.pickTimeoutCell(reachable);
    const burntIndex = siegeCellIndex(state.size, burntCell);
    const closedBy = [...state.closedBy];
    closedBy[burntIndex] = null;
    const nextState: SiegeRoundState = { ...state, closedBy };
    const effects: Effect<SiegeEvent>[] = [
      {
        type: 'RECORD_ACTION',
        action: { participantId: holder, kind: 'TURN_TIMEOUT', cell: burntIndex, points: 0, at: now },
      },
      {
        type: 'EMIT',
        event: {
          type: 'MISSED',
          roundNo: state.roundNo,
          turnNo: state.turnNo,
          participantId: holder,
          cell: burntCell,
          reason: 'TIMEOUT',
          usedEntityId: null,
          wrongEntityId: null,
        },
      },
    ];
    const next = this.passTurn(nextState, now);
    return { state: next.state, effects: [...effects, ...next.effects] };
  }

  /** Leaving mid-board awards the board to the opponent with no points (08 §25.2 step 5, as GRID). */
  participantLeft(state: SiegeRoundState, who: ParticipantId): Step {
    if (state.phase === 'CLOSED' || !state.participants.includes(who)) return { state, effects: [] };
    const other = otherParticipant(state, who);
    return this.closeRound(state, other, 'FORFEIT', 'FORFEIT', null, state.points);
  }

  private move(
    state: SiegeRoundState,
    from: ParticipantId,
    to: SiegeCellCoord,
    targetIndex: number,
    answer: SiegeMoveAnswer & { entityId: string },
    now: Date,
  ): Step {
    const fromCell = state.positions[from];
    const fromIndex = siegeCellIndex(state.size, fromCell);
    const closedBy = [...state.closedBy];
    closedBy[fromIndex] = from;
    const positions: Record<ParticipantId, SiegeCellCoord> = { ...state.positions, [from]: to };
    const paths: Record<ParticipantId, SiegeCellCoord[]> = {
      ...state.paths,
      [from]: [...(state.paths[from] ?? []), to],
    };
    const movedState: SiegeRoundState = {
      ...state,
      closedBy,
      positions,
      paths,
      usedPlayers: [...state.usedPlayers, answer.entityId],
    };
    const action: RoundAction = {
      participantId: from,
      kind: 'SIEGE_MOVE',
      answer,
      cell: targetIndex,
      isCorrect: true,
      points: 0,
      at: now,
    };
    const effects: Effect<SiegeEvent>[] = [
      { type: 'CANCEL', timer: SIEGE_TURN_TIMER },
      { type: 'RECORD_ACTION', action },
      {
        type: 'EMIT',
        event: {
          type: 'MOVED',
          roundNo: state.roundNo,
          turnNo: state.turnNo,
          participantId: from,
          from: fromCell,
          to,
          entityId: answer.entityId,
        },
      },
    ];
    const next = this.passTurn(movedState, now);
    return { state: next.state, effects: [...effects, ...next.effects] };
  }

  private burnTarget(
    state: SiegeRoundState,
    from: ParticipantId,
    cell: SiegeCellCoord,
    targetIndex: number,
    answer: SiegeMoveAnswer,
    reason: 'WRONG' | 'PLAYER_ALREADY_USED',
    now: Date,
  ): Step {
    const closedBy = [...state.closedBy];
    closedBy[targetIndex] = null;
    const nextState: SiegeRoundState = { ...state, closedBy };
    const action: RoundAction = {
      participantId: from,
      kind: 'SIEGE_MOVE',
      answer,
      cell: targetIndex,
      isCorrect: false,
      points: 0,
      at: now,
    };
    const effects: Effect<SiegeEvent>[] = [
      { type: 'CANCEL', timer: SIEGE_TURN_TIMER },
      { type: 'RECORD_ACTION', action },
      {
        type: 'EMIT',
        event: {
          type: 'MISSED',
          roundNo: state.roundNo,
          turnNo: state.turnNo,
          participantId: from,
          cell,
          reason,
          ...(reason === 'WRONG' && this.config.showWrongAnswers && answer.text !== undefined
            ? { text: answer.text }
            : {}),
          usedEntityId: reason === 'PLAYER_ALREADY_USED' ? answer.entityId : null,
          wrongEntityId: reason === 'WRONG' && this.config.showWrongAnswers ? answer.entityId : null,
        },
      },
    ];
    const next = this.passTurn(nextState, now);
    return { state: next.state, effects: [...effects, ...next.effects] };
  }

  private passTurn(state: SiegeRoundState, now: Date): Step {
    const nextPlayer = otherParticipant(state, state.turnOf) ?? state.turnOf;
    return this.beginTurn(state, nextPlayer, now);
  }

  private beginTurn(state: SiegeRoundState, participant: ParticipantId, now: Date): Step {
    const reachable = findReachableCells(state.size, state.closedBy, state.positions, participant);
    if (reachable.length === 0) {
      const winner = otherParticipant(state, participant);
      const points = winner ? addPoints(state.points, winner, this.config.points.roundWin) : state.points;
      return this.closeRound(state, winner, 'TRAPPED', 'TRAPPED', participant, points);
    }
    const turnNo = state.turnNo + 1;
    if (turnNo > this.config.maxTurns) {
      return this.closeOnMaxTurns(state);
    }
    const turnDeadlineAt = new Date(now.getTime() + this.config.turnMs);
    return {
      state: { ...state, turnOf: participant, turnNo, turnDeadlineAt },
      effects: [
        {
          type: 'EMIT',
          event: {
            type: 'TURN',
            roundNo: state.roundNo,
            turnNo,
            participantId: participant,
            turnDeadlineAt,
            reachable,
          },
        },
        {
          type: 'SCHEDULE',
          timer: SIEGE_TURN_TIMER,
          at: new Date(turnDeadlineAt.getTime() + this.config.latencyGraceMs),
        },
      ],
    };
  }

  private closeOnMaxTurns(state: SiegeRoundState): Step {
    const [first, second] = state.participants;
    const firstMoves = first ? findReachableCells(state.size, state.closedBy, state.positions, first).length : 0;
    const secondMoves = second ? findReachableCells(state.size, state.closedBy, state.positions, second).length : 0;
    if (first && firstMoves > secondMoves) {
      return this.closeRound(
        state,
        first,
        'MAX_TURNS',
        'MAX_TURNS',
        null,
        addPoints(state.points, first, this.config.points.roundWin),
      );
    }
    if (second && secondMoves > firstMoves) {
      return this.closeRound(
        state,
        second,
        'MAX_TURNS',
        'MAX_TURNS',
        null,
        addPoints(state.points, second, this.config.points.roundWin),
      );
    }
    const drawPoints = state.participants.reduce(
      (points, id) => addPoints(points, id, this.config.points.roundDraw),
      state.points,
    );
    return this.closeRound(state, null, 'MAX_TURNS', 'MAX_TURNS', null, drawPoints);
  }

  private closeRound(
    state: SiegeRoundState,
    winner: ParticipantId | null,
    endReason: RoundResult['endReason'],
    outcome: SiegeOutcome,
    trappedId: ParticipantId | null,
    points: Record<ParticipantId, number>,
  ): Step {
    return {
      state: { ...state, phase: 'CLOSED', points, outcome, trappedId },
      effects: [
        { type: 'CANCEL', timer: SIEGE_TURN_TIMER },
        {
          type: 'END_ROUND',
          result: {
            winnerParticipantId: winner,
            endReason,
            points,
            stepsRevealed: state.closedBy.filter((owner) => owner !== 'OPEN').length,
          },
        },
      ],
    };
  }
}

function otherParticipant(state: SiegeRoundState, participantId: ParticipantId): ParticipantId | null {
  return state.participants.find((id) => id !== participantId) ?? null;
}

function addPoints(
  points: Record<ParticipantId, number>,
  participant: ParticipantId,
  add: number,
): Record<ParticipantId, number> {
  if (add === 0) return points;
  return { ...points, [participant]: (points[participant] ?? 0) + add };
}

function clonePositions(
  positions: Readonly<Record<ParticipantId, SiegeCellCoord>>,
): Record<ParticipantId, SiegeCellCoord> {
  return Object.fromEntries(Object.entries(positions).map(([id, coord]) => [id, { ...coord }]));
}
