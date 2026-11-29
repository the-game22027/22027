import { SeededRandom } from '../random-source';
import { isRejection } from './game-rules';
import { LEAK_TIMER, ROUND_TIMER, type VaultConfig, type VaultRoundState, VaultRules } from './vault-rules';

const config: VaultConfig = {
  roundMs: 120_000,
  lockoutMs: [3_000, 6_000, 9_000],
  leaks: { firstAtMs: 45_000, everyMs: 15_000, max: 3 },
  latencyGraceMs: 300,
  points: { vaultOpened: 1 },
  maxAnswer: 9999,
};
const T0 = new Date('2026-11-20T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

const rules = new VaultRules(config);
type Step = ReturnType<VaultRules['startRound']>;
const ok = (result: ReturnType<VaultRules['handleCommand']>): Step => {
  if (isRejection(result)) throw new Error(`rejected ${result.code}`);
  return result;
};
const codeOf = (result: ReturnType<VaultRules['handleCommand']>) => (isRejection(result) ? result.code : null);
const events = (step: Step) => step.effects.flatMap((effect) => (effect.type === 'EMIT' ? [effect.event] : []));
const endOf = (step: Step) => step.effects.find((effect) => effect.type === 'END_ROUND');

/** The code [11, 6, 23, 0], for a and b. */
const start = (rulesUsed = rules) => rulesUsed.startRound(1, ['a', 'b'], [11, 6, 23, 0], T0);
const attempt = (state: VaultRoundState, who: string, answers: number[], ms = 1_000) =>
  rules.handleCommand(state, who, { type: 'VAULT_TRY', answers }, at(ms));

describe('VaultRules', () => {
  it('starts with the slot count, the round deadline and the first leak', () => {
    const step = start();
    expect(events(step)).toEqual([
      { type: 'ROUND_STARTED', roundNo: 1, slotCount: 4, roundDeadlineAt: at(120_000), firstLeakAt: at(45_000) },
    ]);
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: ROUND_TIMER, at: at(120_300) });
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: LEAK_TIMER, at: at(45_000) });
  });

  it('the right answers open the vault and win the round', () => {
    const step = ok(attempt(start().state, 'b', [11, 6, 23, 0]));
    expect(endOf(step)).toEqual({
      type: 'END_ROUND',
      result: { winnerParticipantId: 'b', endReason: 'OPENED', points: { b: 1 }, stepsRevealed: 0 },
    });
    expect(step.state.openedBy).toBe('b');
    expect(codeOf(attempt(step.state, 'a', [11, 6, 23, 0]))).toBe('ROUND_CLOSED');
  });

  it('compares slot by slot so ambiguous concatenations like [1, 16, 23, 0] never match [11, 6, 23, 0]', () => {
    const step = ok(attempt(start().state, 'a', [1, 16, 23, 0]));
    expect(step.state.phase).toBe('OPEN');
    expect(events(step)).toEqual([{ type: 'TRIED', roundNo: 1, participantId: 'a', tries: 1 }]);
  });

  it('a wrong try says nothing about which slot is wrong, shows only the try count and locks the player out', () => {
    const step = ok(attempt(start().state, 'a', [11, 6, 22, 0]));
    expect(events(step)).toEqual([{ type: 'TRIED', roundNo: 1, participantId: 'a', tries: 1 }]);
    expect(rules.lockedUntilOf(step.state, 'a', at(1_000))).toEqual(at(4_000));
    expect(codeOf(attempt(step.state, 'a', [11, 6, 23, 0], 3_999))).toBe('LOCKED_OUT');
    expect(codeOf(attempt(step.state, 'b', [11, 6, 23, 0], 2_000))).toBeNull();
    const second = ok(attempt(step.state, 'a', [11, 6, 24, 0], 4_000));
    expect(rules.lockedUntilOf(second.state, 'a', at(4_000))).toEqual(at(10_000));
  });

  it('the lockout grows 3, 6, 9 s and then stays at 9 s', () => {
    let state = start().state;
    let now = 0;
    const waits: number[] = [];
    for (let n = 0; n < 4; n += 1) {
      state = ok(attempt(state, 'a', [0, 0, 0, 0], now)).state;
      const until = rules.lockedUntilOf(state, 'a', at(now));
      waits.push((until?.getTime() ?? 0) - at(now).getTime());
      now = (until?.getTime() ?? 0) - T0.getTime();
    }
    expect(waits).toEqual([3_000, 6_000, 9_000, 9_000]);
  });

  it('refuses answers of the wrong length, negative, non-integer or above the bound', () => {
    const state = start().state;
    expect(codeOf(attempt(state, 'a', [11, 6, 23]))).toBe('INVALID_CODE');
    expect(codeOf(attempt(state, 'a', [11, 6, 23, 0, 1]))).toBe('INVALID_CODE');
    expect(codeOf(attempt(state, 'a', [11, -1, 23, 0]))).toBe('INVALID_CODE');
    expect(codeOf(attempt(state, 'a', [11, 6.5, 23, 0]))).toBe('INVALID_CODE');
    expect(codeOf(attempt(state, 'a', [11, 6, 10_000, 0]))).toBe('INVALID_CODE');
  });

  it('leaks a hidden slot answer to everyone on schedule, up to the max', () => {
    let state = start().state;
    const random = new SeededRandom(3);
    const leaked: number[] = [];
    for (const ms of [45_000, 60_000, 75_000]) {
      const step = rules.handleTimer(state, LEAK_TIMER, random);
      const [event] = events(step);
      if (event?.type !== 'LEAKED') throw new Error('expected a leak');
      expect(event.answer).toBe([11, 6, 23, 0][event.position]);
      expect(event.nextLeakAt).toEqual(ms === 75_000 ? null : at(ms + 15_000));
      leaked.push(event.position);
      state = step.state;
    }
    expect(new Set(leaked).size).toBe(3);
    expect(rules.handleTimer(state, LEAK_TIMER, random).effects).toEqual([]);
  });

  it('a round nobody opens ends with no winner at the deadline, and late tries are refused', () => {
    const state = start().state;
    expect(codeOf(attempt(state, 'a', [11, 6, 23, 0], 120_301))).toBe('ROUND_CLOSED');
    expect(endOf(rules.handleTimer(state, ROUND_TIMER, new SeededRandom(1)))).toMatchObject({
      result: { winnerParticipantId: null, endReason: 'NO_WINNER', points: {} },
    });
  });

  it('a leak that would come after the deadline is never scheduled', () => {
    const short = new VaultRules({ ...config, roundMs: 50_000 });
    const step = short.startRound(1, ['a', 'b'], [1, 10, 23, 4], T0);
    const leak = short.handleTimer(step.state, LEAK_TIMER, new SeededRandom(2));
    expect(events(leak)[0]).toMatchObject({ type: 'LEAKED', nextLeakAt: null });
  });

  it('with 3 players, one leaving drops out and the others still race for the code', () => {
    const three = rules.startRound(1, ['a', 'b', 'c'], [11, 6, 23, 0], T0).state;
    const left = rules.participantLeft(three, 'c');
    expect(endOf(left)).toBeUndefined();
    expect(left.state.participants).toEqual(['a', 'b']);
    expect(left.state.phase).toBe('OPEN');
  });

  it('a forfeit gives the round to the other player without points', () => {
    expect(endOf(rules.participantLeft(start().state, 'a'))).toMatchObject({
      result: { winnerParticipantId: 'b', endReason: 'FORFEIT', points: {} },
    });
  });
});
