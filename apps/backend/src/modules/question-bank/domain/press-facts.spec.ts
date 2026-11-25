import type { KnownEntity } from './answer-catalog';
import { type BundlePlayerFact, type BundlePressCard, findPressFactsProblems } from './press-facts';

const card = (
  cardId: string,
  group: BundlePressCard['group'],
  parentCardId: string | null = null,
): BundlePressCard => ({
  cardId,
  group,
  parentCardId,
  labels: { en: cardId, ar: cardId },
  entityRef: null,
});
const CARDS = [
  card('club:Q8682', 'CLUB'),
  card('origin:continent:africa', 'ORIGIN'),
  card('origin:country:Q79', 'ORIGIN', 'origin:continent:africa'),
  card('era:1985-1990', 'ERA'),
  card('era:after-1990', 'ERA'),
  card('pos:FWD', 'POSITION'),
];
const fact = (externalRef: string, cards: string[], overrides: Partial<BundlePlayerFact> = {}): BundlePlayerFact => ({
  externalRef,
  eligible: true,
  cards,
  evidence: Object.fromEntries(cards.map((cardId) => [cardId, { en: 'e', ar: 'e' }])),
  ...overrides,
});
const catalog = new Map<string, KnownEntity>([
  ['wikidata:Q1', { kind: 'PLAYER', names: { en: 'Salah', ar: 'صلاح' } }],
  ['wikidata:Q2', { kind: 'PLAYER', names: { en: 'Bale', ar: 'بيل' } }],
  ['wikidata:Q8682', { kind: 'CLUB', names: { en: 'Real Madrid', ar: 'ريال مدريد' } }],
]);
const problemsOf = (cards: BundlePressCard[], facts: BundlePlayerFact[]) =>
  findPressFactsProblems({ cards, facts }, (ref) => catalog.get(ref)).join('\n');

describe('findPressFactsProblems', () => {
  it('accepts cards and facts that agree with each other and the catalog', () => {
    expect(problemsOf(CARDS, [fact('wikidata:Q1', ['origin:country:Q79', 'origin:continent:africa', 'pos:FWD'])])).toBe(
      '',
    );
  });

  it.each<[string, BundlePressCard[], BundlePlayerFact[], string]>([
    ['a repeated card', [...CARDS, card('pos:FWD', 'POSITION')], [], 'pos:FWD appears twice'],
    ['a parent on a club card', [card('club:Q1', 'CLUB', 'origin:continent:africa'), ...CARDS], [], 'only an ORIGIN'],
    [
      'a parent that is a country',
      [...CARDS, card('origin:country:Q2', 'ORIGIN', 'origin:country:Q79')],
      [],
      'without a parent',
    ],
    ['a fact card that is not a card', CARDS, [fact('wikidata:Q1', ['league:la-liga'])], 'league:la-liga is not in'],
    ['two eras', CARDS, [fact('wikidata:Q1', ['era:1985-1990', 'era:after-1990'])], 'at most one ERA'],
    ['a player missing from the catalog', CARDS, [fact('wikidata:Q9', ['pos:FWD'])], 'not in the answer catalog'],
    ['a club as a player', CARDS, [fact('wikidata:Q8682', ['pos:FWD'])], 'expected PLAYER'],
    ['a player twice', CARDS, [fact('wikidata:Q1', ['pos:FWD']), fact('wikidata:Q1', ['pos:FWD'])], 'appears twice'],
    ['missing evidence', CARDS, [fact('wikidata:Q2', ['pos:FWD'], { evidence: {} })], 'evidence must be given'],
    ['a player without cards', CARDS, [fact('wikidata:Q2', [])], 'at least one card'],
  ])('reports %s', (_name, cards, facts, problem) => {
    expect(problemsOf(cards, facts)).toContain(problem);
  });
});
