import type { KnownEntity } from './answer-catalog';
import type { BundlePlayerFact } from './press-facts';
import {
  buildRadarProfilesIndex,
  type CompleteRadarProfile,
  findRadarProfileProblems,
  listEligiblePlayersOfPool,
} from './radar-profiles';

const entity = (kind: KnownEntity['kind']): KnownEntity => ({ kind, names: { en: kind, ar: kind } });
const catalog: Record<string, KnownEntity> = { 'wikidata:Q414': entity('COUNTRY'), 'wikidata:Q615': entity('PLAYER') };

const fact = (profile: Partial<NonNullable<BundlePlayerFact['profile']>>): BundlePlayerFact => ({
  externalRef: 'wikidata:Q615',
  eligible: true,
  cards: ['pos:FWD'],
  evidence: { 'pos:FWD': { en: 'Forward', ar: 'مهاجم' } },
  profile: {
    nation: 'wikidata:Q414',
    continent: 'south-america',
    line: 'FWD',
    bornYear: 1987,
    uclTitles: 4,
    worldCupStatus: 'CHAMPION',
    ballonDor: 8,
    topics: [],
    ...profile,
  },
});

describe('findRadarProfileProblems', () => {
  const problemsOf = (facts: BundlePlayerFact[]) => findRadarProfileProblems(facts, (ref) => catalog[ref], 2026);

  it('accepts a profile whose nation is a catalog country, and null fields', () => {
    expect(problemsOf([fact({}), fact({ nation: null, uclTitles: null })])).toEqual([]);
  });

  it('refuses a nation that is not a country, an unknown nation and an impossible birth year', () => {
    expect(problemsOf([fact({ nation: 'wikidata:Q615' })])[0]).toMatch(/is a PLAYER/);
    expect(problemsOf([fact({ nation: 'wikidata:Q1' })])[0]).toMatch(/not in the answer catalog/);
    expect(problemsOf([fact({ bornYear: 1850 })])[0]).toMatch(/outside 1900-2026/);
    expect(problemsOf([fact({ bornYear: 2030 })])[0]).toMatch(/outside 1900-2026/);
  });
});

describe('buildRadarProfilesIndex', () => {
  const profile = (
    entityId: string,
    popularity: number,
    eligible: boolean,
    topics: string[],
  ): CompleteRadarProfile => ({
    entityId,
    popularity,
    eligible,
    nationEntityId: 'n',
    continent: 'europe',
    line: 'MID',
    // Different birth years, so no two test players are twins.
    bornYear: 1900 + entityId.charCodeAt(0),
    uclTitles: 0,
    worldCupStatus: 'NEVER',
    ballonDor: 0,
    topics,
  });

  it('never deals a player whose six facts another player shares, but still judges guesses on him', () => {
    const twin = profile('t1', 80, true, []);
    const index = buildRadarProfilesIndex(
      'v1',
      [twin, { ...twin, entityId: 't2', bornYear: twin.bornYear }, profile('solo', 10, true, [])],
      [],
    );
    expect(index.eligible.map((p) => p.entityId)).toEqual(['solo']);
    expect(index.byEntityId.has('t1')).toBe(true);
  });

  it('deals eligible players best known first, by topic, and judges guesses on every complete profile', () => {
    const index = buildRadarProfilesIndex(
      'v1',
      [profile('b', 10, true, ['egypt']), profile('a', 50, true, ['la-liga']), profile('c', 90, false, ['egypt'])],
      [],
    );
    expect(listEligiblePlayersOfPool(index, null).map((p) => p.entityId)).toEqual(['a', 'b']);
    expect(listEligiblePlayersOfPool(index, 'egypt').map((p) => p.entityId)).toEqual(['b']);
    expect(listEligiblePlayersOfPool(index, 'nowhere')).toEqual([]);
    expect(index.byEntityId.has('c')).toBe(true);
  });
});
