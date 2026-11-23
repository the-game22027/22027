import { SeededRandom } from '../random-source';
import { isRejection } from './game-rules';
import {
  CLUE_TIMER,
  GUESS_TIMER,
  type ImposterCommand,
  type ImposterConfig,
  type ImposterRoundState,
  ImposterRules,
  pickNextImposter,
  shuffleClueOrder,
  VOTE_TIMER,
} from './imposter-rules';

const config: ImposterConfig = {
  clueRounds: 2,
  clueMs: 20_000,
  maxClueLength: 40,
  voteMs: 30_000,
  guessMs: 15_000,
  tieIsCatch: false,
  latencyGraceMs: 300,
  points: { rightVote: 1, onlyRightVote: 1, perMissedVote: 1, rightGuess: 2 },
};
const T0 = new Date('2026-11-23T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

const rules = new ImposterRules(config);
type Step = ReturnType<ImposterRules['startRound']>;
const ok = (result: ReturnType<ImposterRules['handleCommand']>): Step => {
  if (isRejection(result)) throw new Error(`rejected ${result.code}`);
  return result;
};
const codeOf = (result: ReturnType<ImposterRules['handleCommand']>) => (isRejection(result) ? result.code : null);
const events = (step: Step) => step.effects.flatMap((effect) => (effect.type === 'EMIT' ? [effect.event] : []));
const endOf = (step: Step) => {
  const end = step.effects.find((effect) => effect.type === 'END_ROUND');
  return end?.type === 'END_ROUND' ? end.result : null;
};

// Clue order a, b, c, d; the imposter is d.
const start = (rulesUsed = rules) => rulesUsed.startRound(1, ['a', 'b', 'c', 'd'], 'd', T0).state;
const send = (state: ImposterRoundState, who: string, command: ImposterCommand, ms = 1_000, rulesUsed = rules) =>
  rulesUsed.handleCommand(state, who, command, at(ms));
const clue = (state: ImposterRoundState, who: string, text = 'Argentina', ms = 1_000) =>
  ok(send(state, who, { type: 'IMPOSTER_CLUE', text, namesAPlayer: false }, ms)).state;
const allClues = (state: ImposterRoundState) =>
  ['a', 'b', 'c', 'd', 'a', 'b', 'c', 'd'].reduce((current, who) => clue(current, who), state);
const vote = (state: ImposterRoundState, who: string, target: string) =>
  ok(send(state, who, { type: 'IMPOSTER_VOTE', participantId: target })).state;
const votes = (state: ImposterRoundState, ballots: Record<string, string>) =>
  Object.entries(ballots).reduce((current, [who, target]) => vote(current, who, target), state);
const closeVote = (state: ImposterRoundState, rulesUsed = rules) =>
  rulesUsed.handleTimer(state, VOTE_TIMER, at(40_000));

describe('ImposterRules clues', () => {
  it('opens with the first player of the order on a timed turn', () => {
    const step = rules.startRound(1, ['a', 'b', 'c', 'd'], 'd', T0);
    expect(events(step)).toEqual([
      { type: 'TURN', roundNo: 1, participantId: 'a', clueRound: 1, clueDeadlineAt: at(20_000) },
    ]);
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: CLUE_TIMER, at: at(20_300) });
  });

  it('shows a clue to everyone and passes the turn on, round after round, then opens the vote', () => {
    const step = ok(send(start(), 'a', { type: 'IMPOSTER_CLUE', text: '  number   10 ', namesAPlayer: false }));
    expect(events(step)).toEqual([
      { type: 'CLUE', roundNo: 1, participantId: 'a', clueRound: 1, text: 'number 10' },
      { type: 'TURN', roundNo: 1, participantId: 'b', clueRound: 1, clueDeadlineAt: at(21_000) },
    ]);
    const afterFirstRound = ['b', 'c', 'd'].reduce((current, who) => clue(current, who), step.state);
    expect(afterFirstRound.turn).toMatchObject({ participantId: 'a', clueRound: 2 });
    const voting = ['a', 'b', 'c', 'd'].reduce((current, who) => clue(current, who), afterFirstRound);
    expect(voting.phase).toBe('VOTING');
    expect(voting.clues).toHaveLength(8);
  });

  it('shows a missed turn as no clue and moves on', () => {
    const step = rules.handleTimer(start(), CLUE_TIMER, at(20_300));
    expect(events(step)).toEqual([
      { type: 'CLUE', roundNo: 1, participantId: 'a', clueRound: 1, text: null },
      { type: 'TURN', roundNo: 1, participantId: 'b', clueRound: 1, clueDeadlineAt: at(40_300) },
    ]);
  });

  it('refuses a clue out of turn, empty, too long, late, or naming a player, and keeps the turn', () => {
    const state = start();
    expect(codeOf(send(state, 'b', { type: 'IMPOSTER_CLUE', text: 'x', namesAPlayer: false }))).toBe('NOT_YOUR_TURN');
    expect(codeOf(send(state, 'a', { type: 'IMPOSTER_CLUE', text: '   ', namesAPlayer: false }))).toBe('EMPTY_CLUE');
    expect(codeOf(send(state, 'a', { type: 'IMPOSTER_CLUE', text: 'x'.repeat(41), namesAPlayer: false }))).toBe(
      'CLUE_TOO_LONG',
    );
    expect(codeOf(send(state, 'a', { type: 'IMPOSTER_CLUE', text: 'x', namesAPlayer: false }, 20_301))).toBe(
      'NOT_YOUR_TURN',
    );
    expect(codeOf(send(state, 'a', { type: 'IMPOSTER_CLUE', text: 'Messi', namesAPlayer: true }))).toBe(
      'CLUE_NAMES_A_PLAYER',
    );
    expect(clue(state, 'a', 'x'.repeat(40)).turn?.participantId).toBe('b');
  });
});

describe('ImposterRules vote and reveal', () => {
  it('tells everyone who voted, not for whom, once per voter, and lets a vote change until the deadline', () => {
    const voting = allClues(start());
    const first = ok(send(voting, 'a', { type: 'IMPOSTER_VOTE', participantId: 'b' }));
    expect(events(first)).toEqual([{ type: 'VOTED', roundNo: 1, participantId: 'a' }]);
    const changed = ok(send(first.state, 'a', { type: 'IMPOSTER_VOTE', participantId: 'd' }));
    expect(events(changed)).toEqual([]);
    expect(changed.state.votes).toEqual({ a: 'd' });
  });

  it('refuses a vote for yourself, for a stranger, before the vote and after it', () => {
    const voting = allClues(start());
    expect(codeOf(send(voting, 'a', { type: 'IMPOSTER_VOTE', participantId: 'a' }))).toBe('CANNOT_VOTE_FOR_YOURSELF');
    expect(codeOf(send(voting, 'a', { type: 'IMPOSTER_VOTE', participantId: 'z' }))).toBe('UNKNOWN_PARTICIPANT');
    expect(codeOf(send(start(), 'a', { type: 'IMPOSTER_VOTE', participantId: 'd' }))).toBe('VOTE_WINDOW_CLOSED');
    expect(codeOf(send(voting, 'a', { type: 'IMPOSTER_VOTE', participantId: 'd' }, 40_000))).toBe('VOTE_WINDOW_CLOSED');
  });

  it('lets an imposter who is not caught win, one point for every vote that missed them', () => {
    const step = closeVote(votes(allClues(start()), { a: 'b', b: 'c', c: 'b', d: 'a' }));
    expect(events(step)).toContainEqual({
      type: 'REVEALED',
      roundNo: 1,
      imposterId: 'd',
      votes: { a: 'b', b: 'c', c: 'b', d: 'a' },
      caught: false,
      guessDeadlineAt: null,
    });
    expect(endOf(step)).toMatchObject({ winnerParticipantId: 'd', endReason: 'IMPOSTER_ESCAPED', points: { d: 3 } });
  });

  it('does not count a tie at the top as a catch, unless the config says so', () => {
    const tied = votes(allClues(start()), { a: 'd', b: 'd', c: 'a', d: 'a' });
    expect(closeVote(tied).state.caught).toBe(false);
    const strict = new ImposterRules({ ...config, tieIsCatch: true });
    expect(closeVote(tied, strict).state.caught).toBe(true);
  });

  it('shows a missing vote as null and catches nobody when nobody voted', () => {
    const step = closeVote(allClues(start()));
    expect(events(step)).toContainEqual(
      expect.objectContaining({ type: 'REVEALED', votes: { a: null, b: null, c: null, d: null }, caught: false }),
    );
  });
});

describe('ImposterRules last guess and points', () => {
  // d has 2 votes, a and b 1 each: caught.
  const caught = () => closeVote(votes(allClues(start()), { a: 'd', b: 'd', c: 'a', d: 'b' }));

  it('gives a caught imposter one timed guess, and only them', () => {
    const step = caught();
    expect(events(step)).toContainEqual(
      expect.objectContaining({ type: 'REVEALED', caught: true, guessDeadlineAt: at(55_000) }),
    );
    expect(step.effects).toContainEqual({ type: 'SCHEDULE', timer: GUESS_TIMER, at: at(55_300) });
    const guess: ImposterCommand = { type: 'IMPOSTER_GUESS', answer: { entityId: null, text: 'x' }, right: false };
    expect(codeOf(send(step.state, 'a', guess, 41_000))).toBe('NOT_THE_IMPOSTER');
    expect(codeOf(send(step.state, 'd', guess, 55_301))).toBe('GUESS_WINDOW_CLOSED');
    expect(codeOf(send(allClues(start()), 'd', guess))).toBe('GUESS_WINDOW_CLOSED');
  });

  it('scores right voters, with a bonus only for a lone right vote, when the guess is wrong', () => {
    const step = ok(
      send(
        caught().state,
        'd',
        { type: 'IMPOSTER_GUESS', answer: { entityId: 'e1', text: 'x' }, right: false },
        41_000,
      ),
    );
    // a and b voted right (1 each, not alone); c missed: 1 for d.
    expect(endOf(step)).toMatchObject({
      winnerParticipantId: null,
      endReason: 'IMPOSTER_CAUGHT',
      points: { a: 1, b: 1, d: 1 },
    });
  });

  it('wins the round back for the imposter with a right guess', () => {
    const right = ok(
      send(caught().state, 'd', { type: 'IMPOSTER_GUESS', answer: { entityId: 'secret', text: 'messi' }, right: true }),
    );
    expect(endOf(right)).toMatchObject({
      winnerParticipantId: 'd',
      endReason: 'IMPOSTER_GUESSED',
      points: { a: 1, b: 1, d: 3 },
    });
  });

  it('gives the lone right voter the bonus', () => {
    const state = votes(allClues(start()), { a: 'd', b: 'c', c: 'b', d: 'b' });
    // b has 2 votes, the imposter 1: not caught; a voted right alone.
    expect(endOf(closeVote(state))?.points).toEqual({ a: 2, d: 2 });
  });

  it('counts a missing guess as a wrong one', () => {
    const step = rules.handleTimer(caught().state, GUESS_TIMER, at(55_300));
    expect(step.effects).toContainEqual(
      expect.objectContaining({
        type: 'RECORD_ACTION',
        action: expect.objectContaining({ kind: 'IMPOSTER_GUESS', isCorrect: false }),
      }),
    );
    expect(endOf(step)?.endReason).toBe('IMPOSTER_CAUGHT');
  });
});

describe('ImposterRules leaving', () => {
  it('skips a player who left when their turn comes, and moves on at once if it was theirs', () => {
    const step = rules.participantLeft(start(), 'a', at(500));
    expect(events(step)).toEqual([
      { type: 'TURN', roundNo: 1, participantId: 'b', clueRound: 1, clueDeadlineAt: at(20_500) },
    ]);
    const second = ['b', 'c', 'd'].reduce((current, who) => clue(current, who), step.state);
    expect(second.turn).toMatchObject({ participantId: 'b', clueRound: 2 });
  });

  it('ends the round with no winner and no points when the imposter leaves', () => {
    expect(endOf(rules.participantLeft(start(), 'd', at(500)))).toMatchObject({
      winnerParticipantId: null,
      endReason: 'IMPOSTER_LEFT',
      points: {},
    });
  });

  it("drops a leaver's vote", () => {
    const voting = votes(allClues(start()), { a: 'd', b: 'd' });
    expect(rules.participantLeft(voting, 'a', at(35_000)).state.votes).toEqual({ b: 'd' });
  });
});

describe('picking the imposter and the order', () => {
  it('makes nobody imposter twice before everyone has been once, and never twice in a row', () => {
    const players = ['a', 'b', 'c', 'd'];
    const random = new SeededRandom(7);
    const past: string[] = [];
    for (let round = 0; round < 12; round++) past.push(pickNextImposter(players, past, random));
    for (let cycle = 0; cycle < 3; cycle++) expect(new Set(past.slice(cycle * 4, cycle * 4 + 4)).size).toBe(4);
    for (let index = 1; index < past.length; index++) expect(past[index]).not.toBe(past[index - 1]);
  });

  it('shuffles the order without losing anyone', () => {
    const order = shuffleClueOrder(['a', 'b', 'c', 'd', 'e'], new SeededRandom(3));
    expect([...order].sort()).toEqual(['a', 'b', 'c', 'd', 'e']);
  });
});
