import type { RandomSource } from '../random-source';

/** Card groups (08 §20.2); question-bank's `PressCardGroup`, repeated to keep the domain plain. */
export type PressGroup = 'ORIGIN' | 'POSITION' | 'ERA' | 'CLUB' | 'LEAGUE' | 'HONOUR';

export interface DeckCard {
  cardId: string;
  group: PressGroup;
  /** A country card's continent card; null otherwise. */
  parentCardId: string | null;
}

/**
 * The cards and who fits them, as bitsets over the eligible players (08 §20.6): bit `i` of every mask is player `i`,
 * 32 players per word, the best known first. Built by the runner from question-bank's facts index.
 */
export interface PressDeck {
  /** In a stable order, so a seeded deal always gives the same cards. */
  cards: ReadonlyMap<string, DeckCard>;
  maskOfCard: ReadonlyMap<string, Uint32Array>;
  /** Entity ids of the eligible players, by bit. */
  playerOfBit: readonly string[];
  bitOfPlayer: ReadonlyMap<string, number>;
}

/** The hidden tiers by how many eligible, unburned players fit the stack with the card (08 §20.2, DEC-89). */
export interface PressTiers {
  /** `wideFrom` or more players: wide. */
  wideFrom: number;
  /** From `tightFrom` to `wideFrom - 1`: tight; below `tightFrom` (at least 1): razor. */
  tightFrom: number;
}

export interface DealRules {
  cardsPerTurn: number;
  maxClubCards: number;
  tiers: PressTiers;
}

export function countPlayersInMask(mask: Uint32Array): number {
  let count = 0;
  for (const word of mask) {
    let rest = word;
    while (rest !== 0) {
      rest &= rest - 1;
      count += 1;
    }
  }
  return count;
}

/** Players `a` and `b` share, without `burned`; `b` may be null for "every player". */
export function intersectMasks(a: Uint32Array, b: Uint32Array | null, burned: Uint32Array | null): Uint32Array {
  const result = new Uint32Array(a.length);
  for (let word = 0; word < a.length; word++) {
    result[word] = a[word] & (b === null ? 0xffffffff : b[word]) & ~(burned?.[word] ?? 0);
  }
  return result;
}

/** The eligible, unburned players who fit every card of the stack. */
export function findPoolOfStack(deck: PressDeck, stack: readonly string[], burned: Uint32Array): Uint32Array {
  const [first, ...rest] = stack;
  const firstMask = first === undefined ? undefined : deck.maskOfCard.get(first);
  if (!firstMask) return new Uint32Array(Math.ceil(deck.playerOfBit.length / 32));
  let pool = intersectMasks(firstMask, null, burned);
  for (const cardId of rest) {
    const mask = deck.maskOfCard.get(cardId);
    pool = mask ? intersectMasks(pool, mask, null) : new Uint32Array(pool.length);
  }
  return pool;
}

/** The entity ids of a mask's players, best known first. */
export function listPlayersOfMask(deck: PressDeck, mask: Uint32Array, limit = Infinity): string[] {
  const players: string[] = [];
  for (let word = 0; word < mask.length && players.length < limit; word++) {
    for (let bit = 0; bit < 32 && players.length < limit; bit++) {
      if ((mask[word] >>> bit) & 1) {
        const player = deck.playerOfBit[word * 32 + bit];
        if (player !== undefined) players.push(player);
      }
    }
  }
  return players;
}

/** A burned-names mask: the eligible players among `entityIds` (others never fit a dealt card anyway). */
export function buildBurnedMask(deck: PressDeck, entityIds: readonly string[]): Uint32Array {
  const mask = new Uint32Array(Math.ceil(deck.playerOfBit.length / 32));
  for (const entityId of entityIds) {
    const bit = deck.bitOfPlayer.get(entityId);
    if (bit !== undefined) mask[bit >>> 5] |= 1 << (bit & 31);
  }
  return mask;
}

/**
 * Whether a card may join the stack by its group (08 §20.2): one POSITION, one ERA, up to `maxClubCards` CLUB, one
 * ORIGIN or a continent then one of its countries, any number of LEAGUE and HONOUR, never the same card twice.
 */
export function isCardAllowedOnStack(card: DeckCard, stack: readonly DeckCard[], maxClubCards: number): boolean {
  if (stack.some((onStack) => onStack.cardId === card.cardId)) return false;
  const sameGroup = stack.filter((onStack) => onStack.group === card.group);
  switch (card.group) {
    case 'POSITION':
    case 'ERA':
      return sameGroup.length === 0;
    case 'CLUB':
      return sameGroup.length < maxClubCards;
    case 'ORIGIN': {
      if (sameGroup.length === 0) return true;
      const [only] = sameGroup;
      return sameGroup.length === 1 && only.parentCardId === null && card.parentCardId === only.cardId;
    }
    case 'LEAGUE':
    case 'HONOUR':
      return true;
  }
}

/**
 * Up to `cardsPerTurn` cards that narrow the stack and keep it provable (08 §20.2): with the card, at least one
 * eligible, unburned player fits, and fewer than now. One card from each hidden tier (wide, tight, razor) when it
 * has one, the rest from any tier, shuffled; the tier is never told. Empty when no card narrows the stack.
 */
export function dealPressCards(
  deck: PressDeck,
  stack: readonly string[],
  burned: Uint32Array,
  random: RandomSource,
  rules: DealRules,
): string[] {
  const pool = findPoolOfStack(deck, stack, burned);
  const poolSize = countPlayersInMask(pool);
  if (poolSize <= 1) return [];
  const stackCards = stack.flatMap((cardId) => deck.cards.get(cardId) ?? []);
  const wide: string[] = [];
  const tight: string[] = [];
  const razor: string[] = [];
  for (const card of deck.cards.values()) {
    if (!isCardAllowedOnStack(card, stackCards, rules.maxClubCards)) continue;
    const mask = deck.maskOfCard.get(card.cardId);
    if (!mask) continue;
    const narrowed = countPlayersInMask(intersectMasks(pool, mask, null));
    if (narrowed === 0 || narrowed >= poolSize) continue;
    if (narrowed >= rules.tiers.wideFrom) wide.push(card.cardId);
    else if (narrowed >= rules.tiers.tightFrom) tight.push(card.cardId);
    else razor.push(card.cardId);
  }
  const dealt: string[] = [];
  for (const tier of [wide, tight, razor]) {
    if (tier.length > 0 && dealt.length < rules.cardsPerTurn) dealt.push(takeAtRandom(tier, random));
  }
  const rest = [...wide, ...tight, ...razor];
  while (dealt.length < rules.cardsPerTurn && rest.length > 0) dealt.push(takeAtRandom(rest, random));
  return shuffle(dealt, random);
}

/** Removes and returns one item at random. */
function takeAtRandom<T>(items: T[], random: RandomSource): T {
  const [taken] = items.splice(Math.floor(random.next() * items.length), 1);
  return taken;
}

function shuffle<T>(items: readonly T[], random: RandomSource): T[] {
  const copy = [...items];
  for (let index = copy.length - 1; index > 0; index--) {
    const other = Math.floor(random.next() * (index + 1));
    [copy[index], copy[other]] = [copy[other], copy[index]];
  }
  return copy;
}
