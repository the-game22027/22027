import { SeededRandom } from '../random-source';
import { isRejection, type Rejection, type RoundResult } from './game-rules';
import {
  type ExclusiveConfig,
  type ExclusiveEvent,
  ExclusiveRules,
  type ExclusiveRoundState,
  findCaptainOfRound,
  PICK_TIMER,
  WRITE_TIMER,
} from './exclusive-rules';

const T0 = new Date('2026-11-30T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);
const config: ExclusiveConfig = {
  pickMs: 10_000,
  writeMs: 25_000,
  latencyGraceMs: 300,
  slots: 3,
  readSlot: 2,
  readsPerRound: 1,
  maxPlayers: 8,
  points: { exclusive: 2, clash: 0, wrong: -1, readHit: 3, readMiss: -1 },
};
const order = ['A', 'B', 'C'];
const accepted = <T>(value: T | Rejection): T => {
  if (isRejection(value)) throw new Error(`rejected: ${value.code}`);
  return value;
};
const code = (value: unknown) => (isRejection(value) ? value.code : 'ACCEPTED');
const eventsOf = (effects: { type: string; event?: ExclusiveEvent }[]) =>
  effects.flatMap((effect) => (effect.type === 'EMIT' && effect.event ? [effect.event] : []));
const resultOf = (effects: { type: string; result?: RoundResult }[]) =>
  effects.find((effect) => effect.type === 'END_ROUND')?.result;

function writing(rules = new ExclusiveRules(config), roundNo = 1): ExclusiveRoundState {
  const started = rules.startRound(roundNo, order, order, T0);
  const captain = started.state.captainId;
  return accepted(rules.handleCommand(started.state, captain, { type: 'EXCLUSIVE_PICK', list: 1 }, at(1000))).state;
}

describe('findCaptainOfRound', () => {
  it('rotates the captain through the order, one per round', () => {
    expect([1, 2, 3, 4].map((round) => findCaptainOfRound(order, round))).toEqual(['A', 'B', 'C', 'A']);
  });
});

describe('ExclusiveRules', () => {
  it('lets only the captain pick, once, and starts writing', () => {
    const rules = new ExclusiveRules(config);
    const started = rules.startRound(2, order, order, T0);
    expect(started.state.captainId).toBe('B');
    expect(code(rules.handleCommand(started.state, 'A', { type: 'EXCLUSIVE_PICK', list: 0 }, at(10)))).toBe(
      'NOT_CAPTAIN',
    );
    expect(code(rules.handleCommand(started.state, 'B', { type: 'EXCLUSIVE_PICK', list: 3 }, at(10)))).toBe(
      'INVALID_LIST',
    );
    const picked = accepted(rules.handleCommand(started.state, 'B', { type: 'EXCLUSIVE_PICK', list: 0 }, at(10)));
    expect(picked.state).toMatchObject({ phase: 'WRITING', list: 0, autoPicked: false });
    expect(eventsOf(picked.effects)[0]).toMatchObject({ type: 'PICKED', list: 0, auto: false });
    expect(code(rules.handleCommand(picked.state, 'B', { type: 'EXCLUSIVE_PICK', list: 1 }, at(20)))).toBe(
      'PICK_WINDOW_CLOSED',
    );
  });

  it('picks a random list for the captain at the pick deadline', () => {
    const rules = new ExclusiveRules(config);
    const started = rules.startRound(1, order, order, T0);
    const timedOut = rules.handleTimer(started.state, PICK_TIMER, new SeededRandom(3), at(10_300));
    expect(timedOut.state).toMatchObject({ phase: 'WRITING', autoPicked: true });
    expect(eventsOf(timedOut.effects)[0]).toMatchObject({ type: 'PICKED', auto: true });
  });

  it('sets, replaces and clears slots, and only shows counts as progress', () => {
    const rules = new ExclusiveRules(config);
    let state = writing(rules);
    const run = (from: string, command: Parameters<ExclusiveRules['handleCommand']>[2], ms = 2000) => {
      const step = accepted(rules.handleCommand(state, from, command, at(ms)));
      state = step.state;
      return step;
    };
    run('A', { type: 'EXCLUSIVE_WRITE', slot: 0, text: 'ميسي' });
    const second = run('A', { type: 'EXCLUSIVE_WRITE', slot: 0, text: 'مودريتش' });
    expect(state.entries.A).toEqual([{ slot: 0, kind: 'NAME', text: 'مودريتش' }]);
    expect(eventsOf(second.effects)).toEqual([
      { type: 'PROGRESS', roundNo: 1, participantId: 'A', filled: 1, locked: false },
    ]);
    run('A', { type: 'EXCLUSIVE_CLEAR', slot: 0 });
    expect(state.entries.A).toEqual([]);
    expect(code(rules.handleCommand(state, 'A', { type: 'EXCLUSIVE_WRITE', slot: 3, text: 'x' }, at(2100)))).toBe(
      'INVALID_SLOT',
    );
  });

  it('puts one read in the read slot, refuses a second, and refuses a name over it', () => {
    const rules = new ExclusiveRules(config);
    let state = writing(rules);
    const send = (command: Parameters<ExclusiveRules['handleCommand']>[2]) =>
      rules.handleCommand(state, 'A', command, at(3000));
    state = accepted(send({ type: 'EXCLUSIVE_READ', targetId: 'B', text: 'كاسياس' })).state;
    expect(state.entries.A).toEqual([{ slot: 2, kind: 'READ', text: 'كاسياس', targetId: 'B' }]);
    expect(code(send({ type: 'EXCLUSIVE_WRITE', slot: 2, text: 'x' }))).toBe('SLOT_IS_READ');
    expect(code(send({ type: 'EXCLUSIVE_READ', targetId: 'A', text: 'x' }))).toBe('INVALID_TARGET');
    expect(code(send({ type: 'EXCLUSIVE_READ', targetId: 'Z', text: 'x' }))).toBe('INVALID_TARGET');
    state = accepted(send({ type: 'EXCLUSIVE_READ', targetId: 'C', text: 'بيكيه' })).state;
    expect(state.entries.A).toEqual([{ slot: 2, kind: 'READ', text: 'بيكيه', targetId: 'C' }]);
    state = accepted(send({ type: 'EXCLUSIVE_CLEAR', slot: 2 })).state;
    expect(state.entries.A).toEqual([]);
  });

  it('refuses reads when readsPerRound is zero', () => {
    const rules = new ExclusiveRules({ ...config, readsPerRound: 0 });
    const state = writing(rules);
    expect(code(rules.handleCommand(state, 'A', { type: 'EXCLUSIVE_READ', targetId: 'B', text: 'x' }, at(3000)))).toBe(
      'NO_READ_LEFT',
    );
  });

  it('refuses writing before the pick and after locking, and closes when everyone locked', () => {
    const rules = new ExclusiveRules(config);
    const started = rules.startRound(1, order, order, T0);
    expect(code(rules.handleCommand(started.state, 'A', { type: 'EXCLUSIVE_WRITE', slot: 0, text: 'x' }, at(10)))).toBe(
      'NOT_WRITING',
    );
    let state = writing(rules);
    const lock = (who: string) => {
      const step = accepted(rules.handleCommand(state, who, { type: 'EXCLUSIVE_LOCK' }, at(5000)));
      state = step.state;
      return step;
    };
    lock('A');
    expect(code(rules.handleCommand(state, 'A', { type: 'EXCLUSIVE_WRITE', slot: 0, text: 'x' }, at(5100)))).toBe(
      'LOCKED',
    );
    lock('B');
    const last = lock('C');
    expect(state.phase).toBe('REVEALING');
    expect(eventsOf(last.effects).map((event) => event.type)).toEqual(['PROGRESS', 'WRITING_CLOSED']);
    expect(code(rules.handleCommand(state, 'A', { type: 'EXCLUSIVE_LOCK' }, at(5200)))).toBe('ROUND_CLOSED');
  });

  it('closes writing at the deadline, and refuses a write after deadline plus grace', () => {
    const rules = new ExclusiveRules(config);
    const state = writing(rules);
    expect(
      code(rules.handleCommand(state, 'A', { type: 'EXCLUSIVE_WRITE', slot: 0, text: 'x' }, at(1000 + 25_301))),
    ).toBe('ROUND_CLOSED');
    const closed = rules.handleTimer(state, WRITE_TIMER, new SeededRandom(1), at(26_400));
    expect(closed.state.phase).toBe('REVEALING');
  });

  it('closes the round with the points and a single best player as the winner', () => {
    const rules = new ExclusiveRules(config);
    const revealing = rules.handleTimer(writing(rules), WRITE_TIMER, new SeededRandom(1), at(26_400)).state;
    const done = rules.finishReveal(revealing, { A: 2, B: 0, C: -1 });
    expect(done.state.phase).toBe('CLOSED');
    expect(resultOf(done.effects)).toMatchObject({
      winnerParticipantId: 'A',
      endReason: 'REVEALED',
      points: { A: 2, B: 0, C: -1 },
    });
    expect(resultOf(rules.finishReveal(revealing, { A: 2, B: 2, C: 0 }).effects)?.winnerParticipantId).toBeNull();
    expect(resultOf(rules.finishReveal(revealing, { A: 0, B: 0, C: 0 }).effects)?.winnerParticipantId).toBeNull();
  });

  it("drops a leaver, ends on a forfeit under three players, and hands a leaving captain's pick to the server", () => {
    const rules = new ExclusiveRules(config);
    const four = rules.startRound(1, ['A', 'B', 'C', 'D'], ['A', 'B', 'C', 'D'], T0);
    const captainLeft = rules.participantLeft(four.state, 'A', 3, at(500));
    expect(captainLeft.state.participants).toEqual(['B', 'C', 'D']);
    expect(captainLeft.effects).toEqual([{ type: 'SCHEDULE', timer: PICK_TIMER, at: at(500) }]);
    const forfeit = rules.participantLeft(rules.participantLeft(four.state, 'D', 3, at(1)).state, 'C', 3, at(2));
    expect(resultOf(forfeit.effects)).toMatchObject({ endReason: 'FORFEIT', winnerParticipantId: null });
  });

  it('skips a captain who left when the next round starts', () => {
    const rules = new ExclusiveRules(config);
    expect(rules.startRound(2, order, ['A', 'C'], T0).state.captainId).toBe('C');
  });
});
