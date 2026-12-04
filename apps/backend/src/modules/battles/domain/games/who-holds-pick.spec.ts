import type { WhoHoldsCondition, WhoHoldsPoolPlayer } from './who-holds-conditions';
import { judgeCardPick } from './who-holds-pick';

const condJuve: WhoHoldsCondition = {
  id: 'club:juve',
  kind: 'club',
  labels: { ar: 'لعب في يوفنتوس', en: 'Played for Juventus' },
  source: 'PRESS',
};
const condBallon: WhoHoldsCondition = {
  id: 'honour:ballon-dor',
  kind: 'honour',
  labels: { ar: 'كسب الكرة الذهبية', en: "Won the Ballon d'Or" },
  source: 'HONOUR',
};

function makePlayer(overrides: Partial<WhoHoldsPoolPlayer> & { ballonDor?: number } = {}): WhoHoldsPoolPlayer {
  return {
    entityId: overrides.entityId ?? 'zidane',
    eligible: overrides.eligible ?? true,
    profile: overrides.profile ?? {
      entityId: overrides.entityId ?? 'zidane',
      nation: 'country:fr',
      continent: 'europe',
      line: 'MID',
      bornYear: 1972,
      uclTitles: 1,
      worldCupStatus: 'CHAMPION',
      ballonDor: overrides.ballonDor ?? 1,
    },
    pressCards: overrides.pressCards ?? new Set(['club:juve']),
  };
}

describe('who-holds-pick', () => {
  const pair: [WhoHoldsCondition, WhoHoldsCondition] = [condJuve, condBallon];

  it('refuses in the exact order: NOT_FOUND -> FACTS_INCOMPLETE -> TOO_OBSCURE -> MISSES_CONDITION -> TAKEN', () => {
    expect(judgeCardPick({ status: 'NOT_FOUND' }, pair, new Set())).toEqual({
      accepted: false,
      code: 'PLAYER_NOT_FOUND',
    });

    expect(judgeCardPick({ status: 'INCOMPLETE', entityId: 'del-piero' }, pair, new Set(['del-piero']))).toEqual({
      accepted: false,
      code: 'PLAYER_FACTS_INCOMPLETE',
    });

    // Obscure AND misses both conditions AND taken -> TOO_OBSCURE wins.
    const obscureMissTaken = makePlayer({
      entityId: 'tacchinardi',
      eligible: false,
      pressCards: new Set(),
      ballonDor: 0,
    });
    expect(judgeCardPick({ status: 'COMPLETE', player: obscureMissTaken }, pair, new Set(['tacchinardi']))).toEqual({
      accepted: false,
      code: 'PLAYER_TOO_OBSCURE',
    });

    // Eligible, misses condition 1, AND taken -> PLAYER_MISSES_CONDITION wins over PLAYER_TAKEN.
    const buffon = makePlayer({ entityId: 'buffon', eligible: true, pressCards: new Set(['club:juve']), ballonDor: 0 });
    expect(judgeCardPick({ status: 'COMPLETE', player: buffon }, pair, new Set(['buffon']))).toEqual({
      accepted: false,
      code: 'PLAYER_MISSES_CONDITION',
      missingConditions: [1],
    });

    // Misses condition 0 only.
    const messi = makePlayer({ entityId: 'messi', eligible: true, pressCards: new Set(['club:barca']), ballonDor: 8 });
    expect(judgeCardPick({ status: 'COMPLETE', player: messi }, pair, new Set())).toEqual({
      accepted: false,
      code: 'PLAYER_MISSES_CONDITION',
      missingConditions: [0],
    });

    // Misses both conditions.
    const neither = makePlayer({ entityId: 'other', eligible: true, pressCards: new Set(), ballonDor: 0 });
    expect(judgeCardPick({ status: 'COMPLETE', player: neither }, pair, new Set())).toEqual({
      accepted: false,
      code: 'PLAYER_MISSES_CONDITION',
      missingConditions: [0, 1],
    });

    // Fits both, but already taken.
    const nedved = makePlayer({ entityId: 'nedved', eligible: true, pressCards: new Set(['club:juve']), ballonDor: 1 });
    expect(judgeCardPick({ status: 'COMPLETE', player: nedved }, pair, new Set(['nedved']))).toEqual({
      accepted: false,
      code: 'PLAYER_TAKEN',
    });
  });

  it('accepts an eligible free player meeting both conditions', () => {
    const zidane = makePlayer({ entityId: 'zidane' });
    expect(judgeCardPick({ status: 'COMPLETE', player: zidane }, pair, new Set(['nedved']))).toEqual({
      accepted: true,
      player: zidane,
    });
  });
});
