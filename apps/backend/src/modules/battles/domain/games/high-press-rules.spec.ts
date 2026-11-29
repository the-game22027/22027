import { SeededRandom } from '../random-source';
import { isRejection } from './game-rules';
import type { DeckCard, PressDeck, PressGroup } from './high-press-deck';
import {
  type HighPressCommand,
  type HighPressConfig,
  type HighPressRoundState,
  HighPressRules,
  PHASE_TIMER,
  readBurnedPressNames,
} from './high-press-rules';

const CARDS: [string, PressGroup, number[]][] = [
  ['club:real', 'CLUB', [0, 1, 2, 3, 4, 5]],
  ['league:pl', 'LEAGUE', [0, 1, 2, 6]],
  ['honour:ucl', 'HONOUR', [0, 1, 3]],
  ['era:1985-1990', 'ERA', [0, 3, 5]],
  ['pos:FWD', 'POSITION', [0, 1]],
  ['origin:continent:europe', 'ORIGIN', [0, 2, 3, 4, 5]],
];

function buildDeck(): PressDeck {
  const playerOfBit = Array.from({ length: 8 }, (_, bit) => `p${bit}`);
  const cards = new Map<string, DeckCard>();
  const maskOfCard = new Map<string, Uint32Array>();
  for (const [cardId, group, players] of CARDS) {
    cards.set(cardId, { cardId, group, parentCardId: null });
    const mask = new Uint32Array(1);
    for (const bit of players) mask[0] |= 1 << bit;
    maskOfCard.set(cardId, mask);
  }
  return { cards, maskOfCard, playerOfBit, bitOfPlayer: new Map(playerOfBit.map((id, bit) => [id, bit])) };
}

const config: HighPressConfig = {
  turnMs: 12_000,
  proveMs: 15_000,
  maxDepth: 5,
  cardsPerTurn: 3,
  maxClubCards: 2,
  tiers: { wideFrom: 5, tightFrom: 2 },
  pots: [6, 10, 16, 24, 34],
  claimsPerRound: 1,
  claimMinDepth: 3,
  turnTimeout: 'OPPONENT_WINS_POT',
  latencyGraceMs: 300,
  showWrongAnswers: true,
};
const T0 = new Date('2026-11-25T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);
const random = () => new SeededRandom(5);
const rules = new HighPressRules(config, buildDeck());

type Step = ReturnType<HighPressRules['startRound']>;
const ok = (result: ReturnType<HighPressRules['handleCommand']>): Step => {
  if (isRejection(result)) throw new Error(`rejected ${result.code}`);
  return result;
};
const codeOf = (result: ReturnType<HighPressRules['handleCommand']>) => (isRejection(result) ? result.code : null);
const events = (step: Step) => step.effects.flatMap((effect) => (effect.type === 'EMIT' ? [effect.event] : []));
const endOf = (step: Step) => {
  const end = step.effects.find((effect) => effect.type === 'END_ROUND');
  return end?.type === 'END_ROUND' ? end.result : null;
};

const start = (burned: readonly string[] = [], rulesUsed = rules) =>
  rulesUsed.startRound(1, ['a', 'b'], 'club:real', 'a', burned, T0, random());
const send = (state: HighPressRoundState, who: string, command: HighPressCommand, ms = 1_000) =>
  rules.handleCommand(state, who, command, at(ms), random());
/** a stacks the Premier League (as if dealt): depth 2, b's turn. */
const afterOneStack = () =>
  ok(send({ ...start().state, dealt: ['league:pl'] }, 'a', { type: 'PRESS_STACK', cardId: 'league:pl' }));
/** Then b stacks the Champions League: depth 3, a's turn. */
const afterTwoStacks = () =>
  ok(
    send(
      { ...afterOneStack().state, dealt: ['honour:ucl'] },
      'b',
      { type: 'PRESS_STACK', cardId: 'honour:ucl' },
      2_000,
    ),
  );
const prove = (verdict: 'RIGHT' | 'WRONG' | 'BURNED', entityId: string | null = 'p0'): HighPressCommand => ({
  type: 'PRESS_PROVE',
  answer: { entityId },
  verdict,
});

describe('HIGH_PRESS rules', () => {
  it('starts on the base card with the first pot, dealt cards for the first player and no challenge yet', () => {
    const step = start();
    const [turn] = events(step);
    expect(step.state.stack).toEqual([{ cardId: 'club:real', addedBy: null }]);
    expect(turn).toMatchObject({ type: 'TURN', participantId: 'a', depth: 1, pot: 6, canStack: true });
    expect(turn).toMatchObject({ canChallenge: false, canClaim: false, turnDeadlineAt: at(12_000) });
    expect(step.state.dealt.length).toBeGreaterThan(0);
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: PHASE_TIMER, at: at(12_300) });
  });

  it('stacks only a dealt card, raises the pot and passes the turn', () => {
    const state = { ...start().state, dealt: ['league:pl'] };
    expect(codeOf(send(state, 'b', { type: 'PRESS_STACK', cardId: 'league:pl' }))).toBe('NOT_YOUR_TURN');
    expect(codeOf(send(state, 'a', { type: 'PRESS_STACK', cardId: 'honour:ucl' }))).toBe('CARD_NOT_DEALT');
    const step = afterOneStack();
    expect(events(step)).toContainEqual({
      type: 'STACKED',
      roundNo: 1,
      participantId: 'a',
      cardId: 'league:pl',
      depth: 2,
      pot: 10,
    });
    expect(events(step).at(-1)).toMatchObject({ type: 'TURN', participantId: 'b', pot: 10, canChallenge: true });
    expect(step.effects).toContainEqual({
      type: 'RECORD_ACTION',
      action: { participantId: 'a', kind: 'PRESS_STACK', cardId: 'league:pl', points: 0, at: at(1_000) },
    });
  });

  it('never lets a player challenge the base card or their own card', () => {
    expect(codeOf(send(start().state, 'a', { type: 'PRESS_CHALLENGE' }))).toBe('NOTHING_TO_CHALLENGE');
  });

  it('allows a claim from depth 3 only, once per round', () => {
    expect(codeOf(send(afterOneStack().state, 'b', { type: 'PRESS_CLAIM' }, 2_000))).toBe('CLAIM_TOO_EARLY');
    const claimed = ok(send(afterTwoStacks().state, 'a', { type: 'PRESS_CLAIM' }, 3_000));
    expect(events(claimed)).toContainEqual({
      type: 'PROVE_STARTED',
      roundNo: 1,
      kind: 'CLAIM',
      callerId: 'a',
      proverId: 'a',
      pot: 16,
      proveDeadlineAt: at(18_000),
    });
    const usedUp = { ...afterTwoStacks().state, claimsLeft: { a: 0, b: 1 } };
    expect(codeOf(send(usedUp, 'a', { type: 'PRESS_CLAIM' }, 3_000))).toBe('CLAIM_USED');
  });

  it('gives the pot to a last stacker who proves the challenged stack, and burns the name', () => {
    const challenged = ok(send(afterOneStack().state, 'b', { type: 'PRESS_CHALLENGE' }, 2_000));
    expect(challenged.state.proof).toMatchObject({ kind: 'CHALLENGE', callerId: 'b', proverId: 'a' });
    expect(codeOf(send(challenged.state, 'b', prove('RIGHT'), 3_000))).toBe('NOT_PROVER');
    expect(codeOf(send(challenged.state, 'a', prove('RIGHT'), 17_400))).toBe('PROVE_WINDOW_CLOSED');
    const proven = ok(send(challenged.state, 'a', prove('RIGHT'), 3_000));
    expect(endOf(proven)).toMatchObject({ winnerParticipantId: 'a', endReason: 'PROVEN', points: { a: 10 } });
    expect(proven.state.burned).toEqual(['p0']);
    expect(readBurnedPressNames(endOf(proven)?.carryOver)).toEqual(['p0']);
  });

  it('gives the pot to the challenger after a wrong or burned proof, and still burns the name', () => {
    const challenged = ok(send(afterOneStack().state, 'b', { type: 'PRESS_CHALLENGE' }, 2_000));
    const wrong = ok(send(challenged.state, 'a', prove('WRONG', 'p7'), 3_000));
    expect(endOf(wrong)).toMatchObject({ winnerParticipantId: 'b', endReason: 'FAILED_PROOF', points: { b: 10 } });
    expect(wrong.state.burned).toEqual(['p7']);
    const burned = ok(send(challenged.state, 'a', prove('BURNED'), 3_000));
    expect(endOf(burned)).toMatchObject({ winnerParticipantId: 'b', endReason: 'FAILED_PROOF' });
  });

  it('gives a failed claim to the last stacker', () => {
    const claimed = ok(send(afterTwoStacks().state, 'a', { type: 'PRESS_CLAIM' }, 3_000));
    const wrong = ok(send(claimed.state, 'a', prove('WRONG', null), 4_000));
    expect(endOf(wrong)).toMatchObject({ winnerParticipantId: 'b', points: { b: 16 } });
    expect(wrong.state.burned).toEqual([]);
  });

  it('gives the pot to the other player when a turn or a proof runs out', () => {
    const turnTimeout = rules.handleTimer(start().state, PHASE_TIMER, at(12_300));
    expect(endOf(turnTimeout)).toMatchObject({ winnerParticipantId: 'b', endReason: 'TURN_TIMEOUT', points: { b: 6 } });
    const challenged = ok(send(afterOneStack().state, 'b', { type: 'PRESS_CHALLENGE' }, 2_000));
    const proofTimeout = rules.handleTimer(challenged.state, PHASE_TIMER, at(17_300));
    expect(endOf(proofTimeout)).toMatchObject({ winnerParticipantId: 'b', endReason: 'FAILED_PROOF' });
    expect(proofTimeout.state.proof?.result).toBe('TIME_UP');
  });

  it('can make a turn timeout lose the pot for everybody', () => {
    const strict = new HighPressRules({ ...config, turnTimeout: 'NOBODY_WINS_POT' }, buildDeck());
    const step = strict.handleTimer(start([], strict).state, PHASE_TIMER, at(12_300));
    expect(endOf(step)).toMatchObject({ winnerParticipantId: null, endReason: 'TURN_TIMEOUT', points: {} });
  });

  it('stops dealing at max depth and refuses another card', () => {
    const shallow = new HighPressRules({ ...config, maxDepth: 2 }, buildDeck());
    const first = shallow.startRound(1, ['a', 'b'], 'club:real', 'a', [], T0, random());
    const stacked = shallow.handleCommand(
      { ...first.state, dealt: ['league:pl'] },
      'a',
      { type: 'PRESS_STACK', cardId: 'league:pl' },
      at(1_000),
      random(),
    );
    if (isRejection(stacked)) throw new Error(stacked.code);
    expect(stacked.state.dealt).toEqual([]);
    expect(shallow.findChoices(stacked.state)).toEqual({ canStack: false, canChallenge: true, canClaim: true });
    const full = shallow.handleCommand(
      { ...stacked.state, dealt: ['honour:ucl'] },
      'b',
      { type: 'PRESS_STACK', cardId: 'honour:ucl' },
      at(2_000),
      random(),
    );
    expect(isRejection(full) && full.code).toBe('STACK_FULL');
  });

  it('never deals a card that only names already burned fit', () => {
    // Everyone but p0 burned: Real Madrid has one fitting player left, so nothing can narrow the stack.
    const step = start(['p1', 'p2', 'p3', 'p4', 'p5']);
    expect(step.state.dealt).toEqual([]);
    expect(rules.findChoices(step.state)).toMatchObject({ canStack: false, canClaim: true });
  });

  it('closes the round without points when a player leaves', () => {
    const step = rules.participantLeft(afterOneStack().state, 'a');
    expect(endOf(step)).toMatchObject({ winnerParticipantId: 'b', endReason: 'FORFEIT', points: {} });
  });
});
