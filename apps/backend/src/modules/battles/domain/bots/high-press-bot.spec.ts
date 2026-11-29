import { buildBurnedMask, type DeckCard, type PressDeck, type PressGroup } from '../games/high-press-deck';
import { SeededRandom } from '../random-source';
import {
  decideHighPressBotMove,
  decideHighPressBotProof,
  drawPlayersTheBotKnows,
  type HighPressBotStyle,
  type HighPressBotTurn,
} from './high-press-bot';

const CARDS: [string, PressGroup, number[]][] = [
  ['club:real', 'CLUB', [0, 1, 2, 3, 4, 5]],
  ['league:pl', 'LEAGUE', [0, 1, 2]],
  ['honour:ucl', 'HONOUR', [0, 1, 3]],
  ['pos:FWD', 'POSITION', [4]],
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

const deck = buildDeck();
const knows = (...players: string[]) => buildBurnedMask(deck, players);
const style: HighPressBotStyle = { challengeChance: 1, claimFromPot: 16, bluffChance: 0 };
const random = () => new SeededRandom(9);
const turn = (overrides: Partial<HighPressBotTurn> = {}): HighPressBotTurn => ({
  stack: ['club:real'],
  dealt: ['league:pl', 'honour:ucl', 'pos:FWD'],
  burned: buildBurnedMask(deck, []),
  pot: 6,
  choices: { canStack: true, canChallenge: false, canClaim: false },
  ...overrides,
});

describe('HIGH_PRESS bot', () => {
  it('knows players by fame band, from the chances of its profile', () => {
    expect([...drawPlayersTheBotKnows(deck, [1, 1, 1, 1, 1], random())]).toEqual([0xff]);
    expect([...drawPlayersTheBotKnows(deck, [0, 0, 0, 0, 0], random())]).toEqual([0]);
  });

  it('stacks the tightest dealt card it can still prove', () => {
    // It knows p1 and p4: the Premier League keeps p1 (3 fit), the Champions League keeps p1 (3 fit), FWD keeps p4 (1 fit).
    const move = decideHighPressBotMove(deck, turn(), knows('p1', 'p4'), style, random());
    expect(move).toEqual({ type: 'STACK', cardId: 'pos:FWD' });
  });

  it('bluffs with a card it cannot prove when told to', () => {
    const move = decideHighPressBotMove(deck, turn(), knows('p4'), { ...style, bluffChance: 1 }, random());
    expect(move?.type).toBe('STACK');
    expect(move).not.toEqual({ type: 'STACK', cardId: 'pos:FWD' });
  });

  it('challenges when it knows nobody who fits the stack', () => {
    const challenge = turn({
      stack: ['club:real', 'honour:ucl'],
      choices: { canStack: true, canChallenge: true, canClaim: false },
    });
    expect(decideHighPressBotMove(deck, challenge, knows('p6'), style, random())).toEqual({ type: 'CHALLENGE' });
  });

  it('claims a big pot it knows a name for', () => {
    const claim = turn({ pot: 16, choices: { canStack: true, canChallenge: true, canClaim: true } });
    expect(decideHighPressBotMove(deck, claim, knows('p0'), style, random())).toEqual({ type: 'CLAIM' });
    expect(decideHighPressBotMove(deck, { ...claim, pot: 10 }, knows('p0'), style, random())?.type).toBe('STACK');
  });

  it('proves with the best-known fitting name it knows, else the known name that fits the most cards', () => {
    const stack = ['club:real', 'honour:ucl'];
    expect(decideHighPressBotProof(deck, stack, buildBurnedMask(deck, []), knows('p3', 'p1'))).toBe('p1');
    expect(decideHighPressBotProof(deck, stack, buildBurnedMask(deck, ['p1']), knows('p3', 'p1'))).toBe('p3');
    expect(
      decideHighPressBotProof(deck, ['club:real', 'pos:FWD'], buildBurnedMask(deck, ['p4']), knows('p2', 'p6')),
    ).toBe('p2');
    expect(decideHighPressBotProof(deck, stack, buildBurnedMask(deck, []), knows())).toBeNull();
  });
});
