import { SeededRandom } from '../random-source';
import { isRejection, type Rejection, type RoundResult } from './game-rules';
import { countHitTiles, isCandidateConsistentWithReading, type RadarProfile, readRadar } from './radar-reading';
import {
  HIDE_TIMER,
  HUNT_TIMER,
  type RadarConfig,
  type RadarEvent,
  type RadarRoundState,
  RadarRules,
} from './radar-rules';

const T0 = new Date('2026-11-30T20:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

const config: RadarConfig = {
  axes: ['NATION', 'POSITION', 'BORN', 'UCL', 'WORLD_CUP', 'BALLON_DOR'],
  near: { bornYears: 2, titles: 1 },
  hideMs: 10_000,
  huntMs: 75_000,
  maxGuesses: 3,
  latencyGraceMs: 300,
  noFindRule: 'MOST_HITS',
  points: { roundWin: 1 },
};

const profile = (entityId: string, fields: Partial<RadarProfile> = {}): RadarProfile => ({
  entityId,
  nation: 'country:ar',
  continent: 'south-america',
  line: 'FWD',
  bornYear: 1987,
  uclTitles: 4,
  worldCupStatus: 'CHAMPION',
  ballonDor: 8,
  ...fields,
});

const MESSI = profile('messi');
const DROGBA = profile('drogba', {
  nation: 'country:ci',
  continent: 'africa',
  bornYear: 1978,
  uclTitles: 1,
  worldCupStatus: 'PLAYED',
  ballonDor: 0,
});
const MANE = profile('mane', {
  nation: 'country:sn',
  continent: 'africa',
  bornYear: 1992,
  uclTitles: 1,
  worldCupStatus: 'PLAYED',
  ballonDor: 0,
});
const CAFU = profile('cafu', {
  nation: 'country:br',
  line: 'DEF',
  bornYear: 1970,
  uclTitles: 1,
  worldCupStatus: 'CHAMPION',
  ballonDor: 0,
});
const NEUER = profile('neuer', {
  nation: 'country:de',
  continent: 'europe',
  line: 'GK',
  bornYear: 1986,
  uclTitles: 2,
  ballonDor: 0,
});

const accepted = <T>(value: T | Rejection): T => {
  if (isRejection(value)) throw new Error(`rejected: ${value.code}`);
  return value;
};
const eventsOf = (effects: { type: string; event?: RadarEvent }[]) =>
  effects.flatMap((effect) => (effect.type === 'EMIT' && effect.event ? [effect.event] : []));
const resultOf = (effects: { type: string; result?: RoundResult }[]) =>
  effects.find((effect) => effect.type === 'END_ROUND')?.result;

/** P1 is dealt Cafu, Neuer, Messi and hides Messi for P2; P2 is dealt Mané, Drogba, Neuer and hides Mané for P1. */
function startHunt(rules = new RadarRules(config)): RadarRoundState {
  const started = rules.startRound(
    1,
    ['P1', 'P2'],
    { P1: [CAFU, NEUER, MESSI], P2: [MANE, DROGBA, NEUER] },
    { P1: 1, P2: 1 },
    T0,
  );
  const random = new SeededRandom(1);
  const afterP1 = accepted(rules.handleCommand(started.state, 'P1', { type: 'RADAR_HIDE', card: 2 }, at(1000), random));
  return accepted(rules.handleCommand(afterP1.state, 'P2', { type: 'RADAR_HIDE', card: 0 }, at(2000), random)).state;
}

describe('readRadar', () => {
  it('colours each axis from the hidden player and shows the guessed value', () => {
    const tiles = readRadar(DROGBA, MANE, config);
    expect(tiles.map((tile) => tile.state)).toEqual(['NEAR', 'HIT', 'MISS', 'HIT', 'HIT', 'HIT']);
    expect(tiles[0]?.value).toEqual({ code: 'country:ci' });
    expect(tiles[2]).toMatchObject({ axis: 'BORN', arrow: 'UP', value: { number: 1978 } });
  });

  it('is near within the configured ranges and arrows point to the hidden value', () => {
    const tiles = readRadar(NEUER, MESSI, config);
    expect(tiles[1]?.state).toBe('MISS');
    expect(tiles[2]).toMatchObject({ state: 'NEAR', arrow: 'UP' });
    expect(tiles[3]).toMatchObject({ state: 'MISS', arrow: 'UP' });
    expect(readRadar(CAFU, MESSI, config)[1]?.state).toBe('MISS');
    expect(readRadar(CAFU, NEUER, config)[1]?.state).toBe('NEAR');
  });

  it('gives six greens only for the hidden player', () => {
    expect(countHitTiles(readRadar(MANE, MANE, config))).toBe(6);
  });

  it('tells which candidates fit a reading', () => {
    const tiles = readRadar(DROGBA, MANE, config);
    expect(isCandidateConsistentWithReading(MANE, DROGBA, tiles, config)).toBe(true);
    expect(isCandidateConsistentWithReading(MESSI, DROGBA, tiles, config)).toBe(false);
  });
});

describe('RadarRules', () => {
  it('starts in hiding and hunts once both players hid', () => {
    const rules = new RadarRules(config);
    const started = rules.startRound(1, ['P1', 'P2'], { P1: [MESSI], P2: [MANE] }, { P1: 1, P2: 1 }, T0);
    expect(started.state.phase).toBe('HIDING');
    const random = new SeededRandom(2);
    const one = accepted(rules.handleCommand(started.state, 'P1', { type: 'RADAR_HIDE', card: 0 }, at(500), random));
    expect(eventsOf(one.effects).map((event) => event.type)).toEqual(['HIDDEN']);
    expect(rules.handleCommand(one.state, 'P1', { type: 'RADAR_HIDE', card: 0 }, at(600), random)).toEqual({
      rejected: true,
      code: 'ALREADY_HID',
    });
    const two = accepted(rules.handleCommand(one.state, 'P2', { type: 'RADAR_HIDE', card: 0 }, at(700), random));
    expect(two.state.phase).toBe('HUNTING');
    expect(eventsOf(two.effects).map((event) => event.type)).toEqual(['HIDDEN', 'HUNT_STARTED']);
    expect(rules.findTargetOf(two.state, 'P1')?.entityId).toBe('mane');
  });

  it('refuses a card outside the deal and a guess before the hunt', () => {
    const rules = new RadarRules(config);
    const started = rules.startRound(1, ['P1', 'P2'], { P1: [MESSI], P2: [MANE] }, { P1: 1, P2: 1 }, T0);
    const random = new SeededRandom(3);
    expect(rules.handleCommand(started.state, 'P1', { type: 'RADAR_HIDE', card: 3 }, at(1), random)).toEqual({
      rejected: true,
      code: 'INVALID_CARD',
    });
    expect(rules.handleCommand(started.state, 'P1', { type: 'RADAR_GUESS', guessed: MANE }, at(1), random)).toEqual({
      rejected: true,
      code: 'NOT_HUNTING',
    });
  });

  it('hides a random card for whoever missed the hiding deadline', () => {
    const rules = new RadarRules(config);
    const started = rules.startRound(1, ['P1', 'P2'], { P1: [MESSI, CAFU], P2: [MANE] }, { P1: 1, P2: 1 }, T0);
    const random = new SeededRandom(4);
    const one = accepted(rules.handleCommand(started.state, 'P2', { type: 'RADAR_HIDE', card: 0 }, at(500), random));
    const timedOut = rules.handleTimer(one.state, HIDE_TIMER, random, at(10_300));
    expect(timedOut.state.phase).toBe('HUNTING');
    expect(eventsOf(timedOut.effects)[0]).toMatchObject({ type: 'HIDDEN', participantId: 'P1', auto: true });
  });

  it('reads a guess, refuses a repeat, and ends the round when the hidden player is named', () => {
    const rules = new RadarRules(config);
    const hunting = startHunt(rules);
    const random = new SeededRandom(5);
    const read = accepted(
      rules.handleCommand(hunting, 'P1', { type: 'RADAR_GUESS', guessed: DROGBA, text: 'دروجبا' }, at(3000), random),
    );
    expect(eventsOf(read.effects)[0]).toMatchObject({ type: 'READ', participantId: 'P1', guessNo: 1 });
    expect(rules.handleCommand(read.state, 'P1', { type: 'RADAR_GUESS', guessed: DROGBA }, at(3100), random)).toEqual({
      rejected: true,
      code: 'ALREADY_GUESSED',
    });
    const found = accepted(
      rules.handleCommand(read.state, 'P1', { type: 'RADAR_GUESS', guessed: MANE }, at(4000), random),
    );
    expect(found.state.phase).toBe('CLOSED');
    expect(resultOf(found.effects)).toMatchObject({ winnerParticipantId: 'P1', endReason: 'FOUND', points: { P1: 1 } });
  });

  it('closes the round when everyone used every guess, the most green tiles taking it', () => {
    const rules = new RadarRules(config);
    let state = startHunt(rules);
    const random = new SeededRandom(6);
    const guess = (who: string, guessed: RadarProfile, ms: number) => {
      const step = accepted(rules.handleCommand(state, who, { type: 'RADAR_GUESS', guessed }, at(ms), random));
      state = step.state;
      return step;
    };
    guess('P1', DROGBA, 3000);
    guess('P1', NEUER, 3100);
    guess('P1', CAFU, 3200);
    expect(rules.handleCommand(state, 'P1', { type: 'RADAR_GUESS', guessed: MESSI }, at(3300), random)).toEqual({
      rejected: true,
      code: 'NO_GUESSES_LEFT',
    });
    guess('P2', NEUER, 3400);
    guess('P2', DROGBA, 3500);
    const last = guess('P2', CAFU, 3600);
    expect(resultOf(last.effects)).toMatchObject({ endReason: 'NOBODY_FOUND', winnerParticipantId: 'P1' });
  });

  it('draws a round nobody found with the DRAW rule, and at the hunt deadline', () => {
    const rules = new RadarRules({ ...config, noFindRule: 'DRAW' });
    const hunting = startHunt(rules);
    const random = new SeededRandom(7);
    const read = accepted(
      rules.handleCommand(hunting, 'P1', { type: 'RADAR_GUESS', guessed: DROGBA }, at(3000), random),
    );
    const closed = rules.handleTimer(read.state, HUNT_TIMER, random, at(80_000));
    expect(resultOf(closed.effects)).toMatchObject({
      endReason: 'NOBODY_FOUND',
      winnerParticipantId: null,
      points: {},
    });
  });

  it('refuses a guess after the hunt deadline plus grace', () => {
    const rules = new RadarRules(config);
    const hunting = startHunt(rules);
    expect(
      rules.handleCommand(
        hunting,
        'P1',
        { type: 'RADAR_GUESS', guessed: DROGBA },
        at(2000 + 75_000 + 301),
        new SeededRandom(8),
      ),
    ).toEqual({ rejected: true, code: 'ROUND_CLOSED' });
  });

  it('scouts one axis of the hidden player that is not hit yet, once per battle', () => {
    const rules = new RadarRules(config);
    const hunting = startHunt(rules);
    const random = new SeededRandom(9);
    const read = accepted(
      rules.handleCommand(hunting, 'P1', { type: 'RADAR_GUESS', guessed: DROGBA }, at(3000), random),
    );
    const scouted = accepted(rules.handleCommand(read.state, 'P1', { type: 'RADAR_SCOUT' }, at(3500), random));
    const scout = scouted.state.scouts.P1;
    expect(scout && ['NATION', 'BORN'].includes(scout.axis)).toBe(true);
    expect(scouted.state.scoutsLeft.P1).toBe(0);
    expect(rules.handleCommand(scouted.state, 'P1', { type: 'RADAR_SCOUT' }, at(3600), random)).toEqual({
      rejected: true,
      code: 'NO_SCOUT_LEFT',
    });
  });

  it('gives the round to the other player, without points, when one leaves', () => {
    const rules = new RadarRules(config);
    const left = rules.participantLeft(startHunt(rules), 'P2');
    expect(resultOf(left.effects)).toMatchObject({ winnerParticipantId: 'P1', endReason: 'FORFEIT', points: {} });
  });
});
