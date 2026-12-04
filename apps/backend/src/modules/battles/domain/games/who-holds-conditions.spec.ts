import { SeededRandom } from '../random-source';
import {
  buildConditionPairKey,
  buildWhoHoldsConditionCatalog,
  drawConditionPairForSeat,
  extractPressConditionKind,
  findBroaderCondition,
  findPlayersMeetingCondition,
  type PressCardSummary,
  type WhoHoldsConditionConfig,
  type WhoHoldsPoolPlayer,
} from './who-holds-conditions';

const HONOUR_LABELS: WhoHoldsConditionConfig['honourLabels'] = {
  'honour:world-cup-champion': { ar: 'كسب كأس العالم', en: 'Won the World Cup' },
  'honour:ucl-winner': { ar: 'كسب دوري أبطال أوروبا', en: 'Won the Champions League' },
  'honour:ballon-dor': { ar: 'كسب الكرة الذهبية', en: "Won the Ballon d'Or" },
};

const defaultConfig: WhoHoldsConditionConfig = {
  kinds: ['club', 'league', 'origin:country', 'honour'],
  minPlayersPerPair: 3,
  maxDrawTries: 200,
  honourLabels: HONOUR_LABELS,
};

function makePlayer(
  id: string,
  opts: {
    eligible?: boolean;
    cards: string[];
    uclTitles?: number;
    worldCupStatus?: 'CHAMPION' | 'PLAYED' | 'NEVER';
    ballonDor?: number;
  },
): WhoHoldsPoolPlayer {
  return {
    entityId: id,
    eligible: opts.eligible ?? true,
    profile: {
      entityId: id,
      nation: 'country:fr',
      continent: 'europe',
      line: 'MID',
      bornYear: 1980,
      uclTitles: opts.uclTitles ?? 0,
      worldCupStatus: opts.worldCupStatus ?? 'NEVER',
      ballonDor: opts.ballonDor ?? 0,
    },
    pressCards: new Set(opts.cards),
  };
}

const pressCards: PressCardSummary[] = [
  { cardId: 'club:juve', labels: { ar: 'لعب في يوفنتوس', en: 'Played for Juventus' } },
  { cardId: 'club:real', labels: { ar: 'لعب في ريال مدريد', en: 'Played for Real Madrid' } },
  { cardId: 'league:serie-a', labels: { ar: 'لعب في الدوري الإيطالي', en: 'Played in Serie A' } },
  { cardId: 'origin:country:fr', labels: { ar: 'من فرنسا', en: 'From France' } },
  { cardId: 'origin:continent:europe', labels: { ar: 'أوروبي', en: 'European' } },
  { cardId: 'era:1980-1985', labels: { ar: '1980-1985', en: '1980-1985' } },
  { cardId: 'pos:MID', labels: { ar: 'وسط', en: 'Midfielder' } },
  { cardId: 'honour:ucl', labels: { ar: 'كسب الأبطال (press)', en: 'UCL press card' } },
];

describe('who-holds-conditions', () => {
  const pool: WhoHoldsPoolPlayer[] = [
    makePlayer('p1', {
      cards: ['club:juve', 'league:serie-a', 'origin:country:fr'],
      uclTitles: 1,
      worldCupStatus: 'CHAMPION',
      ballonDor: 1,
    }),
    makePlayer('p2', { cards: ['club:juve', 'league:serie-a', 'origin:country:fr'], uclTitles: 1, ballonDor: 1 }),
    makePlayer('p3', { cards: ['club:juve', 'league:serie-a', 'origin:country:fr'], uclTitles: 2, ballonDor: 1 }),
    makePlayer('p4', { cards: ['club:real', 'origin:country:fr'], uclTitles: 3, worldCupStatus: 'CHAMPION' }),
    makePlayer('p5', { cards: ['club:real'], uclTitles: 4 }),
    makePlayer('p6', { cards: ['club:real'], uclTitles: 2 }),
  ];

  it('extracts press condition kinds accurately', () => {
    expect(extractPressConditionKind('club:Q8682')).toBe('club');
    expect(extractPressConditionKind('league:la-liga')).toBe('league');
    expect(extractPressConditionKind('origin:country:Q79')).toBe('origin:country');
    expect(extractPressConditionKind('origin:continent:africa')).toBe('origin:continent');
    expect(extractPressConditionKind('era:1985-1990')).toBe('era');
    expect(extractPressConditionKind('pos:FWD')).toBe('pos');
  });

  it('builds catalog honoring kinds allowlist and computes honours from radar profiles', () => {
    const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, defaultConfig);
    const ids = catalog.conditions.map((c) => c.id);
    expect(ids).toContain('club:juve');
    expect(ids).toContain('league:serie-a');
    expect(ids).toContain('origin:country:fr');
    expect(ids).toContain('honour:world-cup-champion');
    expect(ids).toContain('honour:ucl-winner');
    expect(ids).toContain('honour:ballon-dor');
    // Excluded by default kinds or replaced by radar profile honours:
    expect(ids).not.toContain('era:1980-1985');
    expect(ids).not.toContain('pos:MID');
    expect(ids).not.toContain('origin:continent:europe');
    expect(ids).not.toContain('honour:ucl');

    const ballonDor = catalog.byId.get('honour:ballon-dor')!;
    expect(findPlayersMeetingCondition(pool, ballonDor).map((p) => p.entityId)).toEqual(['p1', 'p2', 'p3']);
  });

  it('omits honours when configured without honour in conditions.kinds', () => {
    const noHonours = buildWhoHoldsConditionCatalog(pressCards, pool, {
      ...defaultConfig,
      kinds: ['club', 'league', 'origin:country'],
    });
    expect(noHonours.conditions.some((c) => c.kind === 'honour')).toBe(false);
    expect(noHonours.conditions.some((c) => c.kind === 'club')).toBe(true);
  });

  it('finds the broader condition and breaks ties in favour of index 0', () => {
    const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, defaultConfig);
    const fr = catalog.byId.get('origin:country:fr')!; // 4 players
    const juve = catalog.byId.get('club:juve')!; // 3 players
    const real = catalog.byId.get('club:real')!; // 3 players

    expect(findBroaderCondition(catalog, [juve, fr])).toBe(1);
    expect(findBroaderCondition(catalog, [fr, juve])).toBe(0);
    // Tie (3 vs 3) -> index 0
    expect(findBroaderCondition(catalog, [juve, real])).toBe(0);
    expect(findBroaderCondition(catalog, [real, juve])).toBe(0);
  });

  it('draws pairs of different kinds with minPlayersPerPair free players and no duplicates across seats', () => {
    const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, defaultConfig);
    const freeIds = new Set(pool.map((p) => p.entityId));
    const activePairs = new Set<string>();
    const random = new SeededRandom(42);

    for (let seat = 0; seat < 3; seat += 1) {
      const drawn = drawConditionPairForSeat(catalog, freeIds, activePairs, defaultConfig, random);
      expect(drawn).not.toBeNull();
      expect(drawn!.conditions[0].kind).not.toBe(drawn!.conditions[1].kind);
      expect(drawn!.fittingPlayerIds.length).toBeGreaterThanOrEqual(defaultConfig.minPlayersPerPair);
      const key = buildConditionPairKey(drawn!.conditions[0], drawn!.conditions[1]);
      expect(activePairs.has(key)).toBe(false);
      activePairs.add(key);
    }
  });

  it('respects free players only and falls back to >= 1 free player when minPlayersPerPair cannot be met', () => {
    const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, defaultConfig);
    // Only p1 is free -> cannot meet minPlayersPerPair=3, must fall back to a pair with >= 1 free fitting player.
    const freeIds = new Set(['p1']);
    const drawn = drawConditionPairForSeat(
      catalog,
      freeIds,
      new Set(),
      { minPlayersPerPair: 3, maxDrawTries: 10 },
      new SeededRandom(7),
    );
    expect(drawn).not.toBeNull();
    expect(drawn!.conditions[0].kind).not.toBe(drawn!.conditions[1].kind);
    expect(drawn!.fittingPlayerIds).toEqual(['p1']);
  });

  it('returns null when no pair has any free fitting player', () => {
    const catalog = buildWhoHoldsConditionCatalog(pressCards, pool, defaultConfig);
    const drawn = drawConditionPairForSeat(catalog, new Set(), new Set(), defaultConfig, new SeededRandom(1));
    expect(drawn).toBeNull();
  });
});
