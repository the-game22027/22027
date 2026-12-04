import { SeededRandom } from '../random-source';
import { isRejection, type Rejection } from './game-rules';
import {
  buildWhoHoldsConditionCatalog,
  type PressCardSummary,
  type WhoHoldsConditionConfig,
  type WhoHoldsPoolPlayer,
} from './who-holds-conditions';
import {
  chooseTimerOf,
  FLIP_TIMER,
  MAX_MATCH_TIMER,
  PICK_TIMER,
  repickTimerOf,
  surviveTimerOf,
  WhoHoldsRules,
  type WhoHoldsRulesConfig,
  type WhoHoldsStep,
} from './who-holds-rules';

const T0 = new Date('2026-12-04T12:00:00.000Z');
const at = (ms: number) => new Date(T0.getTime() + ms);

const HONOUR_LABELS: WhoHoldsConditionConfig['honourLabels'] = {
  'honour:world-cup-champion': { ar: 'كسب كأس العالم', en: 'Won the World Cup' },
  'honour:ucl-winner': { ar: 'كسب دوري أبطال أوروبا', en: 'Won the Champions League' },
  'honour:ballon-dor': { ar: 'كسب الكرة الذهبية', en: "Won the Ballon d'Or" },
};

const defaultRulesConfig: WhoHoldsRulesConfig = {
  pickMs: 60_000,
  chooseMs: 8_000,
  repickMs: 20_000,
  flipMs: 5_000,
  survivalGraceMs: 5_000,
  wrongLockMs: 4_000,
  maxMatchMs: 1_800_000,
  latencyGraceMs: 300,
  minPlayers: 3,
  points: { rightGuess: 3, survived: 2 },
  starAt: 15,
  conditions: { minPlayersPerPair: 3, maxDrawTries: 200 },
};

const altRulesConfig: WhoHoldsRulesConfig = {
  ...defaultRulesConfig,
  flipMs: 3_000,
  starAt: 9,
  points: { rightGuess: 3, survived: 2 },
};

const pressCards: PressCardSummary[] = [
  { cardId: 'club:juve', labels: { ar: 'لعب في يوفنتوس', en: 'Juventus' } },
  { cardId: 'club:real', labels: { ar: 'لعب في ريال مدريد', en: 'Real Madrid' } },
  { cardId: 'league:serie-a', labels: { ar: 'الدوري الإيطالي', en: 'Serie A' } },
  { cardId: 'league:la-liga', labels: { ar: 'الدوري الإسباني', en: 'La Liga' } },
  { cardId: 'origin:country:fr', labels: { ar: 'فرنسا', en: 'France' } },
  { cardId: 'origin:country:br', labels: { ar: 'البرازيل', en: 'Brazil' } },
];

function buildPool(): WhoHoldsPoolPlayer[] {
  const players: WhoHoldsPoolPlayer[] = [];
  for (let i = 1; i <= 15; i += 1) {
    players.push({
      entityId: `player-${String(i)}`,
      eligible: true,
      profile: {
        entityId: `player-${String(i)}`,
        nation: i % 2 === 0 ? 'country:fr' : 'country:br',
        continent: i % 2 === 0 ? 'europe' : 'south-america',
        line: 'MID',
        bornYear: 1970 + i,
        uclTitles: i % 3 === 0 ? 2 : 1,
        worldCupStatus: i % 2 === 0 ? 'CHAMPION' : 'PLAYED',
        ballonDor: i <= 6 ? 1 : 0,
      },
      pressCards: new Set([
        i <= 8 ? 'club:juve' : 'club:real',
        i <= 10 ? 'league:serie-a' : 'league:la-liga',
        i % 2 === 0 ? 'origin:country:fr' : 'origin:country:br',
      ]),
    });
  }
  return players;
}

function expectAccepted(step: WhoHoldsStep | Rejection): WhoHoldsStep {
  if (isRejection(step)) throw new Error(`Expected accepted, got rejection ${step.code}`);
  return step;
}

function findFittingFreePlayer(
  pool: readonly WhoHoldsPoolPlayer[],
  state: WhoHoldsStep['state'],
  seatId: string,
): WhoHoldsPoolPlayer {
  const used = new Set(state.usedEntityIds);
  const pair = state.seats[seatId].pendingConditions!.conditions;
  const found = pool.find((player) => {
    if (used.has(player.entityId)) return false;
    return pair.every((cond) =>
      cond.source === 'PRESS'
        ? player.pressCards.has(cond.id)
        : cond.id === 'honour:ballon-dor'
          ? player.profile.ballonDor >= 1
          : cond.id === 'honour:ucl-winner'
            ? player.profile.uclTitles >= 1
            : player.profile.worldCupStatus === 'CHAMPION',
    );
  });
  if (!found) throw new Error(`No fitting player for ${seatId}`);
  return found;
}

describe('WhoHoldsRules', () => {
  const pool = buildPool();
  const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, {
    kinds: ['club', 'league', 'origin:country', 'honour'],
    minPlayersPerPair: 3,
    maxDrawTries: 200,
    honourLabels: HONOUR_LABELS,
  });

  function startAndReadyAll(rules: WhoHoldsRules, seed = 10) {
    const random = new SeededRandom(seed);
    let step = rules.startRound(1, ['P1', 'P2', 'P3'], catalog, pool, T0, random);
    for (const id of ['P1', 'P2', 'P3']) {
      const player = findFittingFreePlayer(pool, step.state, id);
      step = expectAccepted(
        rules.handleCommand(
          step.state,
          id,
          { type: 'WHO_HOLDS_PICK', resolution: { status: 'COMPLETE', player }, text: player.entityId },
          catalog,
          pool,
          at(1_000),
          random,
        ),
      );
      step = expectAccepted(
        rules.handleCommand(step.state, id, { type: 'WHO_HOLDS_SHOW', condition: 0 }, catalog, pool, at(2_000), random),
      );
    }
    return { state: step.state, effects: step.effects, random };
  }

  it('transitions PICKING -> PLAYING once all seats pick and choose, then flips tiles on the ticker', () => {
    const rules = new WhoHoldsRules(defaultRulesConfig);
    const { state, effects, random } = startAndReadyAll(rules);
    expect(state.phase).toBe('PLAYING');
    expect(state.nextFlipAt).toEqual(at(2_000 + 5_000));
    expect(effects.some((e) => e.type === 'EMIT' && e.event.type === 'STARTED')).toBe(true);
    expect(effects.filter((e) => e.type === 'EMIT' && e.event.type === 'CARD_PLACED')).toHaveLength(3);

    const flipped = rules.handleTimer(state, FLIP_TIMER, catalog, pool, random, at(7_000));
    const flipEvent = flipped.effects.find((e) => e.type === 'EMIT' && e.event.type === 'TILE_FLIPPED');
    expect(flipEvent).toBeDefined();
    expect(flipped.state.nextFlipAt).toEqual(at(12_000));
  });

  it('never re-deals a pair that a card on the table already holds', () => {
    const rules = new WhoHoldsRules(defaultRulesConfig);
    const pairKeyOf = (ids: string[]) => [...ids].sort().join('|');
    for (let seed = 1; seed <= 60; seed += 1) {
      const { state, random } = startAndReadyAll(rules, seed);
      const p1Card = state.seats.P1.card!;
      const caught = expectAccepted(
        rules.handleCommand(
          state,
          'P2',
          {
            type: 'WHO_HOLDS_GUESS',
            targetId: 'P1',
            cardNo: p1Card.cardNo,
            resolution: { status: 'KNOWN_PLAYER', entityId: p1Card.entityId, match: 'EXACT' },
            text: p1Card.entityId,
          },
          catalog,
          pool,
          at(8_000),
          random,
        ),
      );
      const repick = caught.state.seats.P1.pendingConditions;
      if (!repick) continue;
      const tablePairs = ['P2', 'P3'].map((id) => {
        const card = caught.state.seats[id].card!;
        return pairKeyOf([card.shown.id, card.hidden.id]);
      });
      expect(tablePairs).not.toContain(pairKeyOf(repick.conditions.map((condition) => condition.id)));
    }
  });

  it('handles wrong guess lockout across every card, unknown guess without lockout, OWN_CARD and CARD_CHANGED', () => {
    const rules = new WhoHoldsRules(defaultRulesConfig);
    const { state, random } = startAndReadyAll(rules);
    const p2Card = state.seats.P2.card!;
    const p3Card = state.seats.P3.card!;

    // OWN_CARD
    const own = rules.handleCommand(
      state,
      'P1',
      {
        type: 'WHO_HOLDS_GUESS',
        targetId: 'P1',
        cardNo: state.seats.P1.card!.cardNo,
        resolution: { status: 'KNOWN_PLAYER', entityId: 'x', match: 'EXACT' },
        text: 'x',
      },
      catalog,
      pool,
      at(3_000),
      random,
    );
    expect(isRejection(own) && own.code).toBe('OWN_CARD');

    // UNKNOWN_PLAYER: no lockout, nothing broadcast
    const unknown = expectAccepted(
      rules.handleCommand(
        state,
        'P1',
        {
          type: 'WHO_HOLDS_GUESS',
          targetId: 'P2',
          cardNo: p2Card.cardNo,
          resolution: { status: 'UNKNOWN_PLAYER' },
          text: 'zzzz',
        },
        catalog,
        pool,
        at(3_000),
        random,
      ),
    );
    expect(unknown.guessResult?.result).toBe('UNKNOWN_PLAYER');
    expect(unknown.effects).toHaveLength(0);
    expect(unknown.state.seats.P1.lockedUntil).toBeNull();

    // WRONG known player -> locked 4s across EVERY card, missed event has no text
    const wrong = expectAccepted(
      rules.handleCommand(
        unknown.state,
        'P1',
        {
          type: 'WHO_HOLDS_GUESS',
          targetId: 'P2',
          cardNo: p2Card.cardNo,
          resolution: { status: 'KNOWN_PLAYER', entityId: 'someone-else', match: 'OTHER_ENTITY' },
          text: 'wrong',
        },
        catalog,
        pool,
        at(4_000),
        random,
      ),
    );
    expect(wrong.guessResult?.result).toBe('WRONG');
    expect(wrong.guessResult?.lockedUntil).toEqual(at(8_000));
    const missed = wrong.effects.find((e) => e.type === 'EMIT' && e.event.type === 'GUESS_MISSED');
    expect(missed).toBeDefined();

    // Trying to guess P3 while locked fails with HAND_LOCKED + lockedUntil
    const locked = rules.handleCommand(
      wrong.state,
      'P1',
      {
        type: 'WHO_HOLDS_GUESS',
        targetId: 'P3',
        cardNo: p3Card.cardNo,
        resolution: { status: 'KNOWN_PLAYER', entityId: p3Card.entityId, match: 'EXACT' },
        text: 'right',
      },
      catalog,
      pool,
      at(7_999),
      random,
    );
    expect(isRejection(locked)).toBe(true);
    if (isRejection(locked)) {
      expect(locked.code).toBe('HAND_LOCKED');
      expect(locked.data).toEqual({ lockedUntil: at(8_000).toISOString() });
    }

    // Lockout expires at 8000ms -> P1 names P3 right (+3), then P2's concurrent guess on P3's old cardNo gets CARD_CHANGED with no lockout
    const right = expectAccepted(
      rules.handleCommand(
        wrong.state,
        'P1',
        {
          type: 'WHO_HOLDS_GUESS',
          targetId: 'P3',
          cardNo: p3Card.cardNo,
          resolution: { status: 'KNOWN_PLAYER', entityId: p3Card.entityId, match: 'EXACT' },
          text: 'right',
        },
        catalog,
        pool,
        at(8_000),
        random,
      ),
    );
    expect(right.guessResult?.result).toBe('RIGHT');
    expect(right.state.seats.P1.count).toBe(3);
    expect(right.state.seats.P3.state).toBe('PICKING');

    const concurrent = rules.handleCommand(
      right.state,
      'P2',
      {
        type: 'WHO_HOLDS_GUESS',
        targetId: 'P3',
        cardNo: p3Card.cardNo,
        resolution: { status: 'KNOWN_PLAYER', entityId: p3Card.entityId, match: 'EXACT' },
        text: 'right',
      },
      catalog,
      pool,
      at(8_010),
      random,
    );
    expect(isRejection(concurrent) && concurrent.code).toBe('CARD_CHANGED');
    expect(right.state.seats.P2.lockedUntil).toBeNull();
  });

  it('awards survival only after grace and only if still unnamed', () => {
    const rules = new WhoHoldsRules(defaultRulesConfig);
    const started = startAndReadyAll(rules);
    let { state } = started;
    const { random } = started;
    let t = 7_000;
    let survivedCardNo: number | null = null;
    // Flip until some card opens all 7 tiles
    for (let i = 0; i < 30; i += 1) {
      const step = rules.handleTimer(state, FLIP_TIMER, catalog, pool, random, at(t));
      state = step.state;
      const scheduled = step.effects.find((e) => e.type === 'SCHEDULE' && e.timer.startsWith('survive:'));
      if (scheduled && scheduled.type === 'SCHEDULE') {
        survivedCardNo = Number(scheduled.timer.slice('survive:'.length));
        expect(scheduled.at).toEqual(at(t + defaultRulesConfig.survivalGraceMs));
        break;
      }
      t += defaultRulesConfig.flipMs;
    }
    expect(survivedCardNo).not.toBeNull();

    // Case 1: survival fires unnamed -> +2 to owner and repick starts
    const survived = rules.handleTimer(
      state,
      surviveTimerOf(survivedCardNo!),
      catalog,
      pool,
      random,
      at(t + defaultRulesConfig.survivalGraceMs),
    );
    const ownerId = Object.values(state.seats).find((s) => s.card?.cardNo === survivedCardNo)!.participantId;
    expect(survived.state.seats[ownerId].count).toBe(2);
    expect(survived.state.seats[ownerId].survived).toBe(1);
    expect(survived.state.seats[ownerId].state).toBe('PICKING');

    // Case 2: named before grace expires -> survival timer does nothing
    const guesserId = ownerId === 'P1' ? 'P2' : 'P1';
    const cardEntityId = state.seats[ownerId].card!.entityId;
    const named = expectAccepted(
      rules.handleCommand(
        state,
        guesserId,
        {
          type: 'WHO_HOLDS_GUESS',
          targetId: ownerId,
          cardNo: survivedCardNo!,
          resolution: { status: 'KNOWN_PLAYER', entityId: cardEntityId, match: 'EXACT' },
          text: cardEntityId,
        },
        catalog,
        pool,
        at(t + 1_000),
        random,
      ),
    );
    expect(named.effects.some((e) => e.type === 'CANCEL' && e.timer === surviveTimerOf(survivedCardNo!))).toBe(true);
    const lateSurvival = rules.handleTimer(
      named.state,
      surviveTimerOf(survivedCardNo!),
      catalog,
      pool,
      random,
      at(t + 5_000),
    );
    expect(lateSurvival.effects).toHaveLength(0);
    expect(lateSurvival.state.seats[ownerId].survived).toBe(0);
  });

  it('awards a star at configured starAt with both default (15) and alternative (9, flipMs 3000) configs', () => {
    for (const cfg of [defaultRulesConfig, altRulesConfig]) {
      const noHonoursCatalog =
        cfg === altRulesConfig
          ? buildWhoHoldsConditionCatalog(pressCards, pool, {
              kinds: ['club', 'league', 'origin:country'],
              minPlayersPerPair: 3,
              maxDrawTries: 200,
              honourLabels: HONOUR_LABELS,
            })
          : catalog;
      const rules = new WhoHoldsRules(cfg);
      const random = new SeededRandom(99);
      let step = rules.startRound(1, ['P1', 'P2', 'P3'], noHonoursCatalog, pool, T0, random);
      // Use pick deadline server auto-picks to enter PLAYING quickly
      step = rules.handleTimer(step.state, PICK_TIMER, noHonoursCatalog, pool, random, at(cfg.pickMs + 500));
      let state = step.state;
      expect(state.phase).toBe('PLAYING');
      expect(state.nextFlipAt).toEqual(at(cfg.pickMs + 500 + cfg.flipMs));

      const catchesNeeded = cfg.starAt / cfg.points.rightGuess;
      let time = cfg.pickMs + 1_000;
      for (let i = 0; i < catchesNeeded; i += 1) {
        const targetCard = state.seats.P2.card!;
        const guess = expectAccepted(
          rules.handleCommand(
            state,
            'P1',
            {
              type: 'WHO_HOLDS_GUESS',
              targetId: 'P2',
              cardNo: targetCard.cardNo,
              resolution: { status: 'KNOWN_PLAYER', entityId: targetCard.entityId, match: 'EXACT' },
              text: targetCard.entityId,
            },
            noHonoursCatalog,
            pool,
            at(time),
            random,
          ),
        );
        state = guess.state;
        if (i < catchesNeeded - 1) {
          expect(state.seats.P1.stars).toBe(0);
          // Server repick P2
          state = rules.handleTimer(
            state,
            repickTimerOf('P2'),
            noHonoursCatalog,
            pool,
            random,
            at(time + cfg.repickMs + 500),
          ).state;
          time += cfg.repickMs + 1_000;
        } else {
          expect(state.seats.P1.stars).toBe(1);
          expect(state.seats.P1.count).toBe(0);
          expect(state.seats.P2.count).toBe(0);
          expect(state.seats.P3.count).toBe(0);
          expect(guess.effects.some((e) => e.type === 'EMIT' && e.event.type === 'STAR_EARNED')).toBe(true);
          // P1 and P3's cards stay intact on the table
          expect(state.seats.P1.card).not.toBeNull();
          expect(state.seats.P3.card).not.toBeNull();
        }
      }
    }
  });

  it('auto-shows broader condition on choose timeout, ends on host command, TIME_UP, or TOO_FEW_PLAYERS', () => {
    const rules = new WhoHoldsRules(defaultRulesConfig);
    const random = new SeededRandom(12);
    let step = rules.startRound(1, ['P1', 'P2', 'P3'], catalog, pool, T0, random);
    const p1Player = findFittingFreePlayer(pool, step.state, 'P1');
    const broader = step.state.seats.P1.pendingConditions!.broader;
    const expectedShownId = step.state.seats.P1.pendingConditions!.conditions[broader].id;
    step = expectAccepted(
      rules.handleCommand(
        step.state,
        'P1',
        { type: 'WHO_HOLDS_PICK', resolution: { status: 'COMPLETE', player: p1Player }, text: 'p1' },
        catalog,
        pool,
        at(1_000),
        random,
      ),
    );
    // Choose timeout for P1
    step = rules.handleTimer(step.state, chooseTimerOf('P1'), catalog, pool, random, at(9_500));
    expect(step.state.seats.P1.state).toBe('READY');
    expect(step.state.seats.P1.card?.auto).toBe(true);
    expect(step.state.seats.P1.card?.shown.id).toBe(expectedShownId);

    // Non-host cannot end
    const nonHostEnd = rules.handleCommand(
      step.state,
      'P2',
      { type: 'WHO_HOLDS_END', hostParticipantId: 'P1' },
      catalog,
      pool,
      at(10_000),
      random,
    );
    expect(isRejection(nonHostEnd) && nonHostEnd.code).toBe('NOT_ROOM_HOST');

    // Host ends
    const hostEnd = expectAccepted(
      rules.handleCommand(
        step.state,
        'P1',
        { type: 'WHO_HOLDS_END', hostParticipantId: 'P1' },
        catalog,
        pool,
        at(10_000),
        random,
      ),
    );
    expect(hostEnd.state.phase).toBe('ENDED');
    expect(hostEnd.state.endReason).toBe('HOST_ENDED');

    // TIME_UP
    const timeUp = rules.handleTimer(step.state, MAX_MATCH_TIMER, catalog, pool, random, at(2_000_000));
    expect(timeUp.state.endReason).toBe('TIME_UP');

    // TOO_FEW_PLAYERS when leaving drops below 3
    const left = rules.participantLeft(step.state, 'P3', at(10_500));
    expect(left.state.phase).toBe('ENDED');
    expect(left.state.endReason).toBe('TOO_FEW_PLAYERS');
  });
});
