import {
  countPlayersInMask,
  findPoolOfStack,
  intersectMasks,
  listPlayersOfMask,
  type PressDeck,
} from '../games/high-press-deck';
import type { HighPressChoices } from '../games/high-press-rules';
import type { RandomSource } from '../random-source';

/** How the HIGH_PRESS bot plays (08 §20.7); config, not constants. */
export interface HighPressBotStyle {
  /** Chance it calls «أثبت!» when it knows nobody who fits the stack. */
  challengeChance: number;
  /** It claims a pot this big or bigger when it knows a fitting name. */
  claimFromPot: number;
  /** Chance it stacks a card it cannot prove itself. */
  bluffChance: number;
}

/**
 * Which eligible players the bot knows, drawn from the seed (08 §20.7). Players are ranked best known first and cut
 * into five fame bands; band `b` is known with the profile's chance for difficulty `b + 1`. Like every bot (ADR-0026)
 * it never reads the pool itself: it only intersects the stack with the players it knows.
 */
export function drawPlayersTheBotKnows(
  deck: PressDeck,
  knowsAnswerByDifficulty: readonly number[],
  random: RandomSource,
): Uint32Array {
  const count = deck.playerOfBit.length;
  const known = new Uint32Array(Math.ceil(count / 32));
  for (let bit = 0; bit < count; bit++) {
    const band = Math.min(4, Math.floor((5 * bit) / Math.max(count, 1)));
    if (random.next() < (knowsAnswerByDifficulty[band] ?? 0)) known[bit >>> 5] |= 1 << (bit & 31);
  }
  return known;
}

export type HighPressBotMove = { type: 'STACK'; cardId: string } | { type: 'CHALLENGE' } | { type: 'CLAIM' } | null;

export interface HighPressBotTurn {
  stack: readonly string[];
  dealt: readonly string[];
  burned: Uint32Array;
  pot: number;
  choices: HighPressChoices;
}

/**
 * The bot's move on its turn (08 §20.7): it claims a big pot it knows a name for; it challenges when it knows nobody
 * who fits; otherwise it stacks the tightest dealt card it can still prove, and now and then one it cannot (a bluff).
 */
export function decideHighPressBotMove(
  deck: PressDeck,
  turn: HighPressBotTurn,
  known: Uint32Array,
  style: HighPressBotStyle,
  random: RandomSource,
): HighPressBotMove {
  const pool = findPoolOfStack(deck, turn.stack, turn.burned);
  const knowsAFittingName = countPlayersInMask(intersectMasks(pool, known, null)) > 0;
  const { canStack, canChallenge, canClaim } = turn.choices;
  if (canClaim && knowsAFittingName && turn.pot >= style.claimFromPot) return { type: 'CLAIM' };
  if (canChallenge && !knowsAFittingName && random.next() < style.challengeChance) return { type: 'CHALLENGE' };
  if (canStack && turn.dealt.length > 0) {
    const fitsWith = (cardId: string, mask: Uint32Array | null): number => {
      const card = deck.maskOfCard.get(cardId);
      return card ? countPlayersInMask(intersectMasks(intersectMasks(pool, card, null), mask, null)) : 0;
    };
    const provable = turn.dealt.filter((cardId) => fitsWith(cardId, known) > 0);
    const unprovable = turn.dealt.filter((cardId) => !provable.includes(cardId));
    const bluffs = unprovable.length > 0 && (provable.length === 0 || random.next() < style.bluffChance);
    if (bluffs) return { type: 'STACK', cardId: unprovable[Math.floor(random.next() * unprovable.length)] };
    const tightest = [...provable].sort((a, b) => fitsWith(a, null) - fitsWith(b, null))[0];
    if (tightest !== undefined) return { type: 'STACK', cardId: tightest };
  }
  if (canChallenge) return { type: 'CHALLENGE' };
  if (canClaim) return { type: 'CLAIM' };
  return null;
}

/**
 * The name the bot proves with (08 §20.7): the best-known fitting player it knows; otherwise the known player who
 * fits the most cards, which loses; null when it knows nobody unburned.
 */
export function decideHighPressBotProof(
  deck: PressDeck,
  stack: readonly string[],
  burned: Uint32Array,
  known: Uint32Array,
): string | null {
  const pool = findPoolOfStack(deck, stack, burned);
  const [best] = listPlayersOfMask(deck, intersectMasks(pool, known, null), 1);
  if (best !== undefined) return best;
  let closest: { entityId: string; cards: number } | null = null;
  for (const entityId of listPlayersOfMask(deck, intersectMasks(known, null, burned))) {
    const bit = deck.bitOfPlayer.get(entityId);
    if (bit === undefined) continue;
    const cards = stack.filter((cardId) => ((deck.maskOfCard.get(cardId)?.[bit >>> 5] ?? 0) >>> (bit & 31)) & 1).length;
    if (!closest || cards > closest.cards) closest = { entityId, cards };
  }
  return closest?.entityId ?? null;
}
