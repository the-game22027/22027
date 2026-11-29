import { SeededRandom } from '../random-source';
import {
  buildBurnedMask,
  countPlayersInMask,
  type DealRules,
  dealPressCards,
  type DeckCard,
  findPoolOfStack,
  isCardAllowedOnStack,
  listPlayersOfMask,
  type PressDeck,
  type PressGroup,
} from './high-press-deck';

/** Eight players p0 (best known) to p7; each card lists the players it fits. */
const CARDS: [string, PressGroup, string | null, number[]][] = [
  ['club:real', 'CLUB', null, [0, 1, 2, 3, 4, 5]],
  ['club:liverpool', 'CLUB', null, [1, 6]],
  ['club:barca', 'CLUB', null, [2, 3]],
  ['league:pl', 'LEAGUE', null, [0, 1, 2, 6]],
  ['honour:ucl', 'HONOUR', null, [0, 1, 3]],
  ['origin:continent:europe', 'ORIGIN', null, [0, 2, 3, 4, 5]],
  ['origin:continent:africa', 'ORIGIN', null, [1, 6]],
  ['origin:country:france', 'ORIGIN', 'origin:continent:europe', [0, 2]],
  ['origin:country:egypt', 'ORIGIN', 'origin:continent:africa', [6]],
  ['pos:FWD', 'POSITION', null, [0, 1]],
  ['pos:MID', 'POSITION', null, [2, 3]],
  ['era:1985-1990', 'ERA', null, [0, 3, 5]],
];

function buildDeck(): PressDeck {
  const playerOfBit = Array.from({ length: 8 }, (_, bit) => `p${bit}`);
  const cards = new Map<string, DeckCard>();
  const maskOfCard = new Map<string, Uint32Array>();
  for (const [cardId, group, parentCardId, players] of CARDS) {
    cards.set(cardId, { cardId, group, parentCardId });
    const mask = new Uint32Array(1);
    for (const bit of players) mask[0] |= 1 << bit;
    maskOfCard.set(cardId, mask);
  }
  return { cards, maskOfCard, playerOfBit, bitOfPlayer: new Map(playerOfBit.map((id, bit) => [id, bit])) };
}

const deck = buildDeck();
const rules: DealRules = { cardsPerTurn: 3, maxClubCards: 2, tiers: { wideFrom: 5, tightFrom: 2 } };
const noneBurned = buildBurnedMask(deck, []);
const card = (cardId: string): DeckCard => {
  const found = deck.cards.get(cardId);
  if (!found) throw new Error(cardId);
  return found;
};

describe('HIGH_PRESS deck', () => {
  it('finds the players who fit every card, best known first, without the burned ones', () => {
    const pool = findPoolOfStack(deck, ['club:real', 'honour:ucl'], noneBurned);
    expect(listPlayersOfMask(deck, pool)).toEqual(['p0', 'p1', 'p3']);
    const withoutP1 = findPoolOfStack(deck, ['club:real', 'honour:ucl'], buildBurnedMask(deck, ['p1', 'unknown']));
    expect(listPlayersOfMask(deck, withoutP1)).toEqual(['p0', 'p3']);
    expect(countPlayersInMask(withoutP1)).toBe(2);
  });

  it('deals one card per hidden tier: wide, tight and razor, never one that empties or does not narrow the stack', () => {
    const dealt = dealPressCards(deck, ['club:real'], noneBurned, new SeededRandom(3), rules);
    expect(dealt).toHaveLength(3);
    // Real Madrid fits 6: Europe keeps 5 (wide); Africa and Liverpool keep 1 (razor); Egypt keeps 0 (never dealt).
    expect(dealt).toContain('origin:continent:europe');
    expect(dealt.filter((id) => id === 'origin:continent:africa' || id === 'club:liverpool')).toHaveLength(1);
    expect(dealt).not.toContain('origin:country:egypt');
    expect(dealt).not.toContain('club:real');
  });

  it('never deals a card that only burned players fit', () => {
    const burned = buildBurnedMask(deck, ['p1']);
    for (let seed = 1; seed <= 20; seed++) {
      const dealt = dealPressCards(deck, ['club:real'], burned, new SeededRandom(seed), rules);
      expect(dealt).not.toContain('origin:continent:africa');
      expect(dealt).not.toContain('club:liverpool');
    }
  });

  it('deals nothing when one player or none fits the stack: no card can narrow it', () => {
    expect(dealPressCards(deck, ['club:real', 'club:liverpool'], noneBurned, new SeededRandom(1), rules)).toEqual([]);
  });

  it('deals the same cards for the same seed', () => {
    const first = dealPressCards(deck, ['league:pl'], noneBurned, new SeededRandom(11), rules);
    const second = dealPressCards(deck, ['league:pl'], noneBurned, new SeededRandom(11), rules);
    expect(second).toEqual(first);
  });

  it('keeps the stacking rules of each group', () => {
    expect(isCardAllowedOnStack(card('origin:country:france'), [card('origin:continent:europe')], 2)).toBe(true);
    expect(isCardAllowedOnStack(card('origin:country:egypt'), [card('origin:continent:europe')], 2)).toBe(false);
    expect(isCardAllowedOnStack(card('origin:continent:europe'), [card('origin:country:france')], 2)).toBe(false);
    expect(isCardAllowedOnStack(card('pos:MID'), [card('pos:FWD')], 2)).toBe(false);
    expect(isCardAllowedOnStack(card('club:barca'), [card('club:real')], 2)).toBe(true);
    expect(isCardAllowedOnStack(card('club:barca'), [card('club:real'), card('club:liverpool')], 2)).toBe(false);
    expect(isCardAllowedOnStack(card('honour:ucl'), [card('league:pl')], 2)).toBe(true);
    expect(isCardAllowedOnStack(card('league:pl'), [card('league:pl')], 2)).toBe(false);
  });
});
