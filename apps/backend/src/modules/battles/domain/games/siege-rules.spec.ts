import { SeededRandom } from '../random-source';
import { isRejection, type Rejection, type RulesStep } from './game-rules';
import {
  findReachableCells,
  SIEGE_CELL_OPEN,
  SIEGE_TURN_TIMER,
  type SiegeCellCoord,
  type SiegeCellOwner,
  type SiegeConfig,
  type SiegeEvent,
  SiegeRules,
  type SiegeRoundState,
  siegeCellIndex,
} from './siege-rules';

const CONFIG: SiegeConfig = {
  turnMs: 20_000,
  maxTurns: 25,
  latencyGraceMs: 500,
  showWrongAnswers: true,
  points: { roundWin: 10, roundDraw: 3 },
};

const T0 = new Date('2026-12-05T12:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

function accepted(step: RulesStep<SiegeRoundState, SiegeEvent> | Rejection): RulesStep<SiegeRoundState, SiegeEvent> {
  if (isRejection(step)) throw new Error(`Expected acceptance, got ${step.code}`);
  return step;
}

function rejectedCode(step: RulesStep<SiegeRoundState, SiegeEvent> | Rejection): string {
  if (!isRejection(step)) throw new Error('Expected rejection');
  return step.code;
}

describe('SiegeRules', () => {
  it('places first mover at bottom-right and rival at top-left, with orthogonal reachability only', () => {
    const rules = new SiegeRules(CONFIG);
    const { state, effects } = rules.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0);

    expect(state.positions).toEqual({ p1: { row: 4, col: 4 }, p2: { row: 0, col: 0 } });
    expect(state.paths).toEqual({ p1: [{ row: 4, col: 4 }], p2: [{ row: 0, col: 0 }] });
    expect(findReachableCells(5, state.closedBy, state.positions, 'p1')).toEqual([
      { row: 3, col: 4 },
      { row: 4, col: 3 },
    ]);
    expect(findReachableCells(5, state.closedBy, state.positions, 'p2')).toEqual([
      { row: 0, col: 1 },
      { row: 1, col: 0 },
    ]);
    // Diagonal (3,3), out-of-bounds (4,5), self (4,4), and distant cells are all unreachable.
    expect(rules.findPreMoveRejection(state, 'p1', { row: 3, col: 3 })?.code).toBe('CELL_NOT_REACHABLE');
    expect(rules.findPreMoveRejection(state, 'p1', { row: 4, col: 5 })?.code).toBe('CELL_NOT_REACHABLE');
    expect(rules.findPreMoveRejection(state, 'p1', { row: 4, col: 4 })?.code).toBe('CELL_NOT_REACHABLE');
    expect(rules.findPreMoveRejection(state, 'p1', { row: 0, col: 0 })?.code).toBe('CELL_NOT_REACHABLE');
    expect(effects.find((e) => e.type === 'EMIT' && e.event.type === 'TURN')).toBeDefined();
  });

  it('excludes closed cells and the cell holding the opponent piece from reachability', () => {
    const mutable: SiegeCellOwner[] = Array.from({ length: 9 }, () => SIEGE_CELL_OPEN);
    mutable[siegeCellIndex(3, { row: 0, col: 1 })] = 'p1';
    mutable[siegeCellIndex(3, { row: 1, col: 0 })] = null;
    const positions = { p1: { row: 1, col: 1 }, p2: { row: 1, col: 2 } };
    // From (1,1): up (0,1) closed by p1, left (1,0) burnt, right (1,2) occupied by p2, only down (2,1) is open.
    expect(findReachableCells(3, mutable, positions, 'p1')).toEqual([{ row: 2, col: 1 }]);
  });

  it('moves on a right unused answer, closes the cell left in mover colour, and alternates turn', () => {
    const rules = new SiegeRules(CONFIG);
    const s0 = rules.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const step = accepted(
      rules.handleCommand(
        s0,
        'p1',
        {
          type: 'SIEGE_MOVE',
          cell: { row: 3, col: 4 },
          answer: { entityId: 'cr7', text: 'Ronaldo', match: 'EXACT' },
          verdict: 'CORRECT',
        },
        at(2_000),
      ),
    );

    expect(step.state.positions.p1).toEqual({ row: 3, col: 4 });
    expect(step.state.paths.p1).toEqual([
      { row: 4, col: 4 },
      { row: 3, col: 4 },
    ]);
    expect(step.state.closedBy[siegeCellIndex(5, { row: 4, col: 4 })]).toBe('p1');
    expect(step.state.closedBy[siegeCellIndex(5, { row: 3, col: 4 })]).toBe('OPEN');
    expect(step.state.usedPlayers).toEqual(['cr7']);
    expect(step.state.turnOf).toBe('p2');
    expect(step.state.turnNo).toBe(2);
    expect(step.effects).toContainEqual({
      type: 'EMIT',
      event: {
        type: 'MOVED',
        roundNo: 1,
        turnNo: 1,
        participantId: 'p1',
        from: { row: 4, col: 4 },
        to: { row: 3, col: 4 },
        entityId: 'cr7',
      },
    });
  });

  it('tracks used players by catalog entity id across the battle so two Ronaldos stay distinct', () => {
    const rules = new SiegeRules(CONFIG);
    const s0 = rules.startRound(1, 5, ['p1', 'p2'], 'p1', ['r9'], T0).state;

    // Different entity id ('cr7') with the same typed text ('رونالدو') succeeds.
    const s1 = accepted(
      rules.handleCommand(
        s0,
        'p1',
        {
          type: 'SIEGE_MOVE',
          cell: { row: 3, col: 4 },
          answer: { entityId: 'cr7', text: 'رونالدو', match: 'EXACT' },
          verdict: 'CORRECT',
        },
        at(1_000),
      ),
    ).state;
    expect(s1.usedPlayers).toEqual(['r9', 'cr7']);

    // Reusing 'r9' from an earlier board burns the target cell and keeps p2 in place.
    const s2 = accepted(
      rules.handleCommand(
        s1,
        'p2',
        {
          type: 'SIEGE_MOVE',
          cell: { row: 0, col: 1 },
          answer: { entityId: 'r9', text: 'رونالدو', match: 'EXACT' },
          verdict: 'CORRECT',
        },
        at(2_000),
      ),
    );
    expect(s2.state.positions.p2).toEqual({ row: 0, col: 0 });
    expect(s2.state.closedBy[siegeCellIndex(5, { row: 0, col: 1 })]).toBeNull();
    expect(s2.effects).toContainEqual({
      type: 'EMIT',
      event: {
        type: 'MISSED',
        roundNo: 1,
        turnNo: 2,
        participantId: 'p2',
        cell: { row: 0, col: 1 },
        reason: 'PLAYER_ALREADY_USED',
        usedEntityId: 'r9',
        wrongEntityId: null,
      },
    });
  });

  it('burns target on wrong answer and respects showWrongAnswers config', () => {
    const withText = new SiegeRules(CONFIG);
    const s0 = withText.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const step1 = accepted(
      withText.handleCommand(
        s0,
        'p1',
        {
          type: 'SIEGE_MOVE',
          cell: { row: 4, col: 3 },
          answer: { entityId: null, text: 'Not a player', match: 'NONE' },
          verdict: 'WRONG',
        },
        at(1_000),
      ),
    );
    expect(step1.state.positions.p1).toEqual({ row: 4, col: 4 });
    expect(step1.state.closedBy[siegeCellIndex(5, { row: 4, col: 3 })]).toBeNull();
    expect(step1.effects).toContainEqual({
      type: 'EMIT',
      event: {
        type: 'MISSED',
        roundNo: 1,
        turnNo: 1,
        participantId: 'p1',
        cell: { row: 4, col: 3 },
        reason: 'WRONG',
        text: 'Not a player',
        usedEntityId: null,
        wrongEntityId: null,
      },
    });

    const hidden = new SiegeRules({ ...CONFIG, showWrongAnswers: false });
    const h0 = hidden.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const h1 = accepted(
      hidden.handleCommand(
        h0,
        'p1',
        {
          type: 'SIEGE_MOVE',
          cell: { row: 4, col: 3 },
          answer: { entityId: 'wrong-entity', text: 'Secret typo', match: 'OTHER_ENTITY' },
          verdict: 'WRONG',
        },
        at(1_000),
      ),
    );
    const missed = h1.effects.find((e) => e.type === 'EMIT' && e.event.type === 'MISSED');
    expect(missed).toEqual({
      type: 'EMIT',
      event: {
        type: 'MISSED',
        roundNo: 1,
        turnNo: 1,
        participantId: 'p1',
        cell: { row: 4, col: 3 },
        reason: 'WRONG',
        usedEntityId: null,
        wrongEntityId: null,
      },
    });
  });

  it('burns the chooser-picked reachable cell on timeout and keeps the mover in place', () => {
    const picked: SiegeCellCoord[] = [];
    const rules = new SiegeRules(CONFIG, (reachable) => {
      const choice = reachable[reachable.length - 1];
      picked.push(choice);
      return choice;
    });
    const s0 = rules.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const step = rules.handleTimer(s0, SIEGE_TURN_TIMER, at(CONFIG.turnMs + CONFIG.latencyGraceMs));

    expect(picked).toEqual([{ row: 4, col: 3 }]);
    expect(step.state.positions.p1).toEqual({ row: 4, col: 4 });
    expect(step.state.closedBy[siegeCellIndex(5, { row: 4, col: 3 })]).toBeNull();
    expect(step.state.turnOf).toBe('p2');
    expect(step.effects).toContainEqual({
      type: 'EMIT',
      event: {
        type: 'MISSED',
        roundNo: 1,
        turnNo: 1,
        participantId: 'p1',
        cell: { row: 4, col: 3 },
        reason: 'TIMEOUT',
        usedEntityId: null,
        wrongEntityId: null,
      },
    });
  });

  it('ends immediately as TRAPPED when the next mover starts a turn with 0 reachable cells', () => {
    const rules = new SiegeRules(CONFIG);
    let state = rules.startRound(1, 3, ['p1', 'p2'], 'p1', [], T0).state;
    // Turn 1 (p1): move (2,2)->(1,2)
    state = accepted(
      rules.handleCommand(
        state,
        'p1',
        { type: 'SIEGE_MOVE', cell: { row: 1, col: 2 }, answer: { entityId: 'a1' }, verdict: 'CORRECT' },
        at(1_000),
      ),
    ).state;
    // Turn 2 (p2): wrong on (0,1) -> burns (0,1); p2 still at (0,0) with only (1,0) left
    state = accepted(
      rules.handleCommand(
        state,
        'p2',
        { type: 'SIEGE_MOVE', cell: { row: 0, col: 1 }, answer: { entityId: null }, verdict: 'WRONG' },
        at(2_000),
      ),
    ).state;
    // Turn 3 (p1): move (1,2)->(1,1)
    state = accepted(
      rules.handleCommand(
        state,
        'p1',
        { type: 'SIEGE_MOVE', cell: { row: 1, col: 1 }, answer: { entityId: 'a2' }, verdict: 'CORRECT' },
        at(3_000),
      ),
    ).state;
    // Turn 4 (p2): wrong on (1,0) -> burns (1,0); now p2 at (0,0) has 0 neighbours!
    state = accepted(
      rules.handleCommand(
        state,
        'p2',
        { type: 'SIEGE_MOVE', cell: { row: 1, col: 0 }, answer: { entityId: null }, verdict: 'WRONG' },
        at(4_000),
      ),
    ).state;
    // Turn 5 (p1): move (1,1)->(2,1) -> next turn is p2 with 0 reachable cells -> TRAPPED!
    const finalStep = accepted(
      rules.handleCommand(
        state,
        'p1',
        { type: 'SIEGE_MOVE', cell: { row: 2, col: 1 }, answer: { entityId: 'a3' }, verdict: 'CORRECT' },
        at(5_000),
      ),
    );
    expect(finalStep.state.phase).toBe('CLOSED');
    expect(finalStep.state.outcome).toBe('TRAPPED');
    expect(finalStep.state.trappedId).toBe('p2');
    const end = finalStep.effects.find((e) => e.type === 'END_ROUND');
    expect(end).toEqual({
      type: 'END_ROUND',
      result: {
        winnerParticipantId: 'p1',
        endReason: 'TRAPPED',
        points: { p1: 10 },
        stepsRevealed: 5,
      },
    });
  });

  it('enforces refusal order without spending the turn', () => {
    const rules = new SiegeRules(CONFIG);
    const s0 = rules.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const late = at(CONFIG.turnMs + CONFIG.latencyGraceMs + 1);

    // Wrong turn beats unreachable cell and closed window.
    expect(
      rejectedCode(
        rules.handleCommand(
          s0,
          'p2',
          { type: 'SIEGE_MOVE', cell: { row: 9, col: 9 }, answer: { entityId: 'x' }, verdict: 'CORRECT' },
          late,
        ),
      ),
    ).toBe('NOT_YOUR_TURN');
    // Unreachable cell beats closed window.
    expect(
      rejectedCode(
        rules.handleCommand(
          s0,
          'p1',
          { type: 'SIEGE_MOVE', cell: { row: 0, col: 0 }, answer: { entityId: 'x' }, verdict: 'CORRECT' },
          late,
        ),
      ),
    ).toBe('CELL_NOT_REACHABLE');
    // Reachable cell past grace -> ANSWER_WINDOW_CLOSED.
    expect(
      rejectedCode(
        rules.handleCommand(
          s0,
          'p1',
          { type: 'SIEGE_MOVE', cell: { row: 3, col: 4 }, answer: { entityId: 'x' }, verdict: 'CORRECT' },
          late,
        ),
      ),
    ).toBe('ANSWER_WINDOW_CLOSED');
  });

  it('resolves MAX_TURNS by more reachable cells, or draw when equal, and respects different configs', () => {
    // Small maxTurns=2 on 5x5: after p1 moves to (3,4) (3 neighbours) and p2 burns (0,1) (1 neighbour), p1 wins.
    const rulesWin = new SiegeRules({ ...CONFIG, turnMs: 5_000, maxTurns: 2, points: { roundWin: 7, roundDraw: 2 } });
    const s0 = rulesWin.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    expect(s0.turnDeadlineAt).toEqual(at(5_000));
    const s1 = accepted(
      rulesWin.handleCommand(
        s0,
        'p1',
        { type: 'SIEGE_MOVE', cell: { row: 3, col: 4 }, answer: { entityId: 'e1' }, verdict: 'CORRECT' },
        at(1_000),
      ),
    ).state;
    const s2 = accepted(
      rulesWin.handleCommand(
        s1,
        'p2',
        { type: 'SIEGE_MOVE', cell: { row: 0, col: 1 }, answer: { entityId: null }, verdict: 'WRONG' },
        at(2_000),
      ),
    );
    expect(s2.state.phase).toBe('CLOSED');
    expect(s2.state.outcome).toBe('MAX_TURNS');
    expect(s2.effects.find((e) => e.type === 'END_ROUND')).toEqual({
      type: 'END_ROUND',
      result: { winnerParticipantId: 'p1', endReason: 'MAX_TURNS', points: { p1: 7 }, stepsRevealed: 2 },
    });

    // Symmetric 2 turns: both burn one neighbour -> both have 1 reachable cell -> draw!
    const rulesDraw = new SiegeRules({ ...CONFIG, maxTurns: 2, points: { roundWin: 7, roundDraw: 2 } });
    const d0 = rulesDraw.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const d1 = accepted(
      rulesDraw.handleCommand(
        d0,
        'p1',
        { type: 'SIEGE_MOVE', cell: { row: 3, col: 4 }, answer: { entityId: null }, verdict: 'WRONG' },
        at(1_000),
      ),
    ).state;
    const d2 = accepted(
      rulesDraw.handleCommand(
        d1,
        'p2',
        { type: 'SIEGE_MOVE', cell: { row: 0, col: 1 }, answer: { entityId: null }, verdict: 'WRONG' },
        at(2_000),
      ),
    );
    expect(d2.effects.find((e) => e.type === 'END_ROUND')).toEqual({
      type: 'END_ROUND',
      result: { winnerParticipantId: null, endReason: 'MAX_TURNS', points: { p1: 2, p2: 2 }, stepsRevealed: 2 },
    });
  });

  it('ends every random board within size² - 2 turns with strictly one cell closed per turn', () => {
    for (const size of [3, 5]) {
      for (let seed = 1; seed <= 100; seed += 1) {
        const rng = new SeededRandom(seed * 100 + size);
        const rules = new SiegeRules(
          { ...CONFIG, maxTurns: size * size },
          (reachable) => reachable[Math.floor(rng.next() * reachable.length)],
        );
        let state = rules.startRound(1, size, ['p1', 'p2'], 'p1', [], T0).state;
        let turnsPlayed = 0;
        let clockMs = 0;
        while (state.phase === 'PLAYING') {
          const closedBefore = state.closedBy.filter((owner) => owner !== 'OPEN').length;
          const reachable = findReachableCells(size, state.closedBy, state.positions, state.turnOf);
          expect(reachable.length).toBeGreaterThan(0);
          const pick = reachable[Math.floor(rng.next() * reachable.length)];
          const roll = rng.next();
          clockMs += 1_000;
          if (roll < 0.55) {
            state = accepted(
              rules.handleCommand(
                state,
                state.turnOf,
                {
                  type: 'SIEGE_MOVE',
                  cell: pick,
                  answer: { entityId: `e-${String(turnsPlayed)}` },
                  verdict: 'CORRECT',
                },
                at(clockMs),
              ),
            ).state;
          } else if (roll < 0.8) {
            state = accepted(
              rules.handleCommand(
                state,
                state.turnOf,
                { type: 'SIEGE_MOVE', cell: pick, answer: { entityId: null }, verdict: 'WRONG' },
                at(clockMs),
              ),
            ).state;
          } else {
            state = rules.handleTimer(state, SIEGE_TURN_TIMER, at(clockMs)).state;
          }
          turnsPlayed += 1;
          const closedAfter = state.closedBy.filter((owner) => owner !== 'OPEN').length;
          expect(closedAfter).toBe(closedBefore + 1);
          expect(turnsPlayed).toBeLessThanOrEqual(size * size - 2);
        }
        expect(state.outcome).toBe('TRAPPED');
        expect(state.trappedId).not.toBeNull();
      }
    }
  });

  it('awards the board on forfeit with no points', () => {
    const rules = new SiegeRules(CONFIG);
    const s0 = rules.startRound(1, 5, ['p1', 'p2'], 'p1', [], T0).state;
    const step = rules.participantLeft(s0, 'p1');
    expect(step.state.phase).toBe('CLOSED');
    expect(step.state.outcome).toBe('FORFEIT');
    expect(step.effects.find((e) => e.type === 'END_ROUND')).toEqual({
      type: 'END_ROUND',
      result: { winnerParticipantId: 'p2', endReason: 'FORFEIT', points: {}, stepsRevealed: 0 },
    });
  });
});
