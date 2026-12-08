import { SeededRandom } from '../random-source';
import { finalCard } from './forged-card.fixtures';
import {
  FORGE_TIMER,
  type ForgedCommand,
  type ForgedConfig,
  ForgedRules,
  type ForgedRoundState,
  findCardSeenBy,
  INVESTIGATE_TIMER,
} from './forged-rules';
import { isRejection, type Rejection, type RulesStep } from './game-rules';

const config: ForgedConfig = {
  forgeMs: 25_000,
  investigateMs: 35_000,
  latencyGraceMs: 500,
  points: { foundAndNamed: 3, foundOnly: 1, fooled: 2, cleanCalled: 3 },
  autoForgeWeights: { GOALS: 4, LINEUP: 5, CAPTAIN: 1 },
};
const at = (ms: number) => new Date(Date.UTC(2026, 11, 5, 12) + ms);
const tools = { cleanBluff: 1, lens: 1 };

function accepted<S, E>(result: RulesStep<S, E> | Rejection): RulesStep<S, E> {
  if (isRejection(result)) throw new Error(`rejected ${result.code}`);
  return result;
}

const code = (result: unknown) => (isRejection(result) ? result.code : 'ACCEPTED');

/** P1 checks card A (forged by P2), P2 checks card B (forged by P1); both are the Liverpool final here. */
function started(rules = new ForgedRules(config)): { rules: ForgedRules; state: ForgedRoundState } {
  const step = rules.startRound(1, ['P1', 'P2'], { P1: finalCard(), P2: finalCard() }, { P1: tools, P2: tools }, at(0));
  return { rules, state: step.state };
}

function send(rules: ForgedRules, state: ForgedRoundState, from: string, command: ForgedCommand, ms = 1000) {
  return rules.handleCommand(state, from, command, at(ms));
}

/** Both forged: P1 lies on P2's card (Origi → aOther), P2 swaps P1's home starter h2 for hBench. */
function bothForged(rules = new ForgedRules(config)) {
  const { state } = started(rules);
  const one = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'G1S', lieId: 'aOther' }));
  return accepted(send(rules, one.state, 'P2', { type: 'FORGE_LIE', slotId: 'H2', lieId: 'hBench' }, 2000));
}

describe('ForgedRules: a swap stays in the line (08 §26.3)', () => {
  it('refuses a bench player of another line with WRONG_POSITION', () => {
    const rules = new ForgedRules(config);
    const card = finalCard();
    const lines = ['GK', 'DEF', 'MID', 'FWD'];
    card.lineups.HOME.starters = card.lineups.HOME.starters.map((starter, index) => ({
      ...starter,
      line: lines[index],
    }));
    card.lineups.HOME.benchLines = ['FWD', 'DEF'];
    const { state } = {
      state: rules.startRound(1, ['P1', 'P2'], { P1: finalCard(), P2: card }, { P1: tools, P2: tools }, at(0)).state,
    };
    const lie = (slotId: string, lieId: string) => code(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId, lieId }));
    expect(lie('H1', 'hBench')).toBe('WRONG_POSITION');
    expect(lie('H1', 'hBench2')).toBe('ACCEPTED');
  });
});

describe('ForgedRules: the score (08 §26.3)', () => {
  it('takes a home-away score that is not the real one, and shows it to the investigator', () => {
    const { rules, state } = started();
    const lie = (lieId: string) => code(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'SC', lieId }));
    expect(lie('0-2')).toBe('LIE_IS_THE_TRUTH');
    expect(lie('two-one')).toBe('LIE_NOT_IN_MATCH');
    expect(lie('123-1')).toBe('LIE_NOT_IN_MATCH');
    expect(lie('1-2')).toBe('ACCEPTED');
    const one = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'SC', lieId: '1-2' }));
    expect(findCardSeenBy(one.state, 'P2')?.score).toEqual({ home: 1, away: 2 });
  });

  it('finds a forged score when the investigator accuses it, and names it with the real one', () => {
    const { rules, state } = started();
    const forged = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'SC', lieId: '1-2' }));
    const both = accepted(send(rules, forged.state, 'P2', { type: 'FORGE_CLEAN' }, 2000));
    const named = accepted(send(rules, both.state, 'P2', { type: 'ACCUSE', slotId: 'SC', truthId: '0-2' }, 3000));
    expect(named.state.verdicts['P2']).toMatchObject({ kind: 'ACCUSE', slotId: 'SC', truthId: '0-2' });
  });
});

describe('ForgedRules: forge (08 §26.3 step 2)', () => {
  it('starts with the forge window and both tools', () => {
    const { rules } = started();
    const step = rules.startRound(
      1,
      ['P1', 'P2'],
      { P1: finalCard(), P2: finalCard() },
      { P1: tools, P2: tools },
      at(0),
    );
    expect(step.state.phase).toBe('FORGE');
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: FORGE_TIMER, at: at(25_500) });
  });

  it('refuses lies the rules do not allow, and keeps the window open', () => {
    const { rules, state } = started();
    const lie = (slotId: string, lieId: string) => code(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId, lieId }));
    expect(lie('H0', 'hBench')).toBe('CAPTAIN_CANNOT_BE_SWAPPED');
    expect(lie('G2S', 'a2')).toBe('NOT_FORGEABLE');
    expect(lie('H2', 'hOther')).toBe('LIE_NOT_IN_MATCH');
    expect(lie('G1S', 'h2')).toBe('LIE_NOT_IN_MATCH');
    expect(lie('G1S', 'aBench')).toBe('LIE_IS_THE_TRUTH');
    expect(lie('HC', 'h0')).toBe('LIE_IS_THE_TRUTH');
    expect(lie('G1S', 'aOther')).toBe('ACCEPTED');
  });

  it('takes one forge per player and starts the investigation when both are in', () => {
    const { rules, state } = started();
    const one = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'G1S', lieId: 'aOther' }));
    expect(code(send(rules, one.state, 'P1', { type: 'FORGE_CLEAN' }))).toBe('ALREADY_FORGED');
    expect(one.state.phase).toBe('FORGE');
    const two = accepted(send(rules, one.state, 'P2', { type: 'FORGE_CLEAN' }, 2000));
    expect(two.state.phase).toBe('INVESTIGATE');
    expect(two.effects).toContainEqual({ type: 'SCHEDULE', timer: INVESTIGATE_TIMER, at: at(37_500) });
  });

  it('shows each investigator the card with the lie in place, and only that one change', () => {
    const { state } = bothForged();
    const seenByP2 = findCardSeenBy(state, 'P2');
    expect(seenByP2?.goals[1]?.scorerId).toBe('aOther');
    expect(seenByP2?.lineups).toEqual(finalCard().lineups);
    const seenByP1 = findCardSeenBy(state, 'P1');
    expect(seenByP1?.lineups.HOME.starters[2]?.playerId).toBe('hBench');
    expect(seenByP1?.goals).toEqual(finalCard().goals);
  });

  it('spends the clean bluff once per battle', () => {
    const rules = new ForgedRules(config);
    const step = rules.startRound(
      1,
      ['P1', 'P2'],
      { P1: finalCard(), P2: finalCard() },
      {
        P1: { cleanBluff: 0, lens: 1 },
        P2: tools,
      },
      at(0),
    );
    expect(code(send(rules, step.state, 'P1', { type: 'FORGE_CLEAN' }))).toBe('NO_TOOL_LEFT');
    const clean = accepted(send(rules, step.state, 'P2', { type: 'FORGE_CLEAN' }));
    expect(clean.state.toolsLeft.P2).toEqual({ cleanBluff: 0, lens: 1 });
  });

  it('forges a random legal lie for whoever has not forged at the deadline', () => {
    const { rules, state } = started();
    const one = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'G1S', lieId: 'aOther' }));
    const timed = rules.handleTimer(one.state, FORGE_TIMER, new SeededRandom(7), at(25_500));
    const forge = timed.state.forges.P2;
    expect(timed.state.phase).toBe('INVESTIGATE');
    expect(forge).toMatchObject({ kind: 'LIE', auto: true });
    if (forge?.kind !== 'LIE') throw new Error('a lie');
    expect(findCardSeenBy(timed.state, 'P1')).not.toEqual(finalCard());
  });
});

describe('ForgedRules: investigate and score (08 §26.3, §26.4)', () => {
  const close = (state: ForgedRoundState, rules: ForgedRules, p1: ForgedCommand, p2: ForgedCommand) => {
    const one = accepted(rules.handleCommand(state, 'P1', p1, at(3000)));
    return accepted(rules.handleCommand(one.state, 'P2', p2, at(4000)));
  };

  it('scores every cell of the table', () => {
    const rules = new ForgedRules(config);
    const forged = bothForged(rules).state;
    // P1 finds the swapped starter and names him; P2 accuses the wrong goal.
    const closed = close(
      forged,
      rules,
      { type: 'ACCUSE', slotId: 'H2', truthId: 'h2' },
      { type: 'ACCUSE', slotId: 'G0S', truthId: 'a3' },
    );
    expect(closed.state.outcomes).toEqual({ P1: 'FOUND_AND_NAMED', P2: 'FOOLED' });
    expect(closed.state.points).toEqual({ P1: 3 + 2, P2: 0 });
    // A wrong name on the right slot, and "clean" on a forged card.
    const second = close(forged, rules, { type: 'ACCUSE', slotId: 'H2', truthId: 'h3' }, { type: 'CALL_CLEAN' });
    expect(second.state.outcomes).toEqual({ P1: 'FOUND_ONLY', P2: 'FOOLED' });
    expect(second.state.points).toEqual({ P1: 1 + 2, P2: 0 });
  });

  it('pays a clean card called clean, and fools an accusation on a clean card', () => {
    const rules = new ForgedRules(config);
    const { state } = started(rules);
    const one = accepted(send(rules, state, 'P1', { type: 'FORGE_CLEAN' }));
    const both = accepted(send(rules, one.state, 'P2', { type: 'FORGE_CLEAN' }, 2000));
    const closed = close(both.state, rules, { type: 'ACCUSE', slotId: 'H3', truthId: null }, { type: 'CALL_CLEAN' });
    expect(closed.state.outcomes).toEqual({ P1: 'FOOLED', P2: 'CLEAN_CALLED' });
    expect(closed.state.points).toEqual({ P1: 0, P2: 3 + 2 });
  });

  it('finds a forged captain on the captain slot or on the fake captain', () => {
    const rules = new ForgedRules(config);
    const { state } = started(rules);
    const one = accepted(send(rules, state, 'P1', { type: 'FORGE_LIE', slotId: 'HC', lieId: 'h2' }));
    const both = accepted(send(rules, one.state, 'P2', { type: 'FORGE_CLEAN' }, 2000));
    const byFake = close(both.state, rules, { type: 'CALL_CLEAN' }, { type: 'ACCUSE', slotId: 'H2', truthId: 'h0' });
    expect(byFake.state.outcomes.P2).toBe('FOUND_AND_NAMED');
    const bySlot = close(both.state, rules, { type: 'CALL_CLEAN' }, { type: 'ACCUSE', slotId: 'HC', truthId: 'h0' });
    expect(bySlot.state.outcomes.P2).toBe('FOUND_AND_NAMED');
  });

  it('counts no verdict by the deadline as fooled', () => {
    const rules = new ForgedRules(config);
    const forged = bothForged(rules).state;
    const timed = rules.handleTimer(forged, INVESTIGATE_TIMER, new SeededRandom(1), at(40_000));
    expect(timed.state.outcomes).toEqual({ P1: 'FOOLED', P2: 'FOOLED' });
    expect(timed.effects).toContainEqual(expect.objectContaining({ type: 'END_ROUND' }));
  });

  it('takes one verdict, refuses an unknown slot, and lends the lens once', () => {
    const rules = new ForgedRules(config);
    const forged = bothForged(rules).state;
    expect(code(rules.handleCommand(forged, 'P1', { type: 'ACCUSE', slotId: 'Z9', truthId: null }, at(3000)))).toBe(
      'UNKNOWN_SLOT',
    );
    const lens = accepted(rules.handleCommand(forged, 'P1', { type: 'LENS' }, at(3000)));
    expect(lens.state.lens).toEqual({ P1: 'LINEUP', P2: null });
    expect(code(rules.handleCommand(lens.state, 'P1', { type: 'LENS' }, at(3100)))).toBe('NO_TOOL_LEFT');
    const verdict = accepted(rules.handleCommand(lens.state, 'P1', { type: 'CALL_CLEAN' }, at(3200)));
    expect(code(rules.handleCommand(verdict.state, 'P1', { type: 'CALL_CLEAN' }, at(3300)))).toBe('ALREADY_ANSWERED');
  });

  it('reads the points from config, not from code', () => {
    const rules = new ForgedRules({ ...config, points: { ...config.points, fooled: 5 } });
    const forged = bothForged(rules).state;
    const closed = close(forged, rules, { type: 'CALL_CLEAN' }, { type: 'CALL_CLEAN' });
    expect(closed.state.points).toEqual({ P1: 5, P2: 5 });
  });

  it('gives the round to the one who stays when the other leaves', () => {
    const { rules, state } = started();
    const step = rules.participantLeft(state, 'P2');
    expect(step.effects).toContainEqual({
      type: 'END_ROUND',
      result: { winnerParticipantId: 'P1', endReason: 'FORFEIT', points: {}, stepsRevealed: 0 },
    });
  });
});
