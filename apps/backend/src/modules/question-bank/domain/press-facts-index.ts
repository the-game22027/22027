import type { PressCardGroup } from './press-facts';
import type { LocalizedText } from './question-content';

/** A HIGH_PRESS card as the engine reads it (08 §20.2). */
export interface PressCardView {
  cardId: string;
  group: PressCardGroup;
  parentCardId: string | null;
  labels: LocalizedText;
}

/** One stored fact: a card that is true for one active catalog player, with its evidence. */
export interface StoredPlayerFact {
  entityId: string;
  popularity: number;
  eligible: boolean;
  cardId: string;
  evidence: LocalizedText;
}

/**
 * Every HIGH_PRESS card and fact in memory, so a deal is a few bitwise ANDs (08 §20.6, ADR-0027).
 *
 * Bit `i` of every mask is `eligiblePlayers[i]`, 32 players per word; the best known player is bit 0, so the
 * lowest set bits of a pool are its best-known examples.
 */
export interface PressFactsIndex {
  /** The import the index was built from: a newer import builds a new index. */
  version: string;
  cards: ReadonlyMap<string, PressCardView>;
  /** Eligible players, best known first. */
  eligiblePlayers: readonly { entityId: string; popularity: number }[];
  /** Per card, the eligible players it fits; every card has a mask, empty when nobody eligible fits it. */
  eligibleMaskOfCard: ReadonlyMap<string, Uint32Array>;
  /** Every player with facts, eligible or not: card id → evidence. */
  factsOfPlayer: ReadonlyMap<string, ReadonlyMap<string, LocalizedText>>;
}

/** Builds the index from the stored cards and the facts of active players. */
export function buildPressFactsIndex(
  version: string,
  cards: readonly PressCardView[],
  facts: readonly StoredPlayerFact[],
): PressFactsIndex {
  const popularityOfEligible = new Map<string, number>();
  const factsOfPlayer = new Map<string, Map<string, LocalizedText>>();
  for (const fact of facts) {
    if (fact.eligible) popularityOfEligible.set(fact.entityId, fact.popularity);
    let ofPlayer = factsOfPlayer.get(fact.entityId);
    if (!ofPlayer) {
      ofPlayer = new Map<string, LocalizedText>();
      factsOfPlayer.set(fact.entityId, ofPlayer);
    }
    ofPlayer.set(fact.cardId, fact.evidence);
  }
  // Best known first; the entity id breaks ties, so the same data always gives the same bits.
  const eligiblePlayers = [...popularityOfEligible]
    .map(([entityId, popularity]) => ({ entityId, popularity }))
    .sort((a, b) => b.popularity - a.popularity || (a.entityId < b.entityId ? -1 : 1));
  const bitOfPlayer = new Map(eligiblePlayers.map((player, bit) => [player.entityId, bit]));
  const words = Math.ceil(eligiblePlayers.length / 32);
  const eligibleMaskOfCard = new Map(cards.map((card) => [card.cardId, new Uint32Array(words)]));
  for (const fact of facts) {
    const bit = bitOfPlayer.get(fact.entityId);
    const mask = eligibleMaskOfCard.get(fact.cardId);
    if (bit === undefined || mask === undefined || !fact.eligible) continue;
    mask[bit >>> 5] |= 1 << (bit & 31);
  }
  return {
    version,
    cards: new Map(cards.map((card) => [card.cardId, card])),
    eligiblePlayers,
    eligibleMaskOfCard,
    factsOfPlayer,
  };
}

/** Every player with facts (eligible or not) who fits every card: the accepted answers of a proof (08 §20.1 step 5). */
export function listPlayersFittingCards(index: PressFactsIndex, cardIds: readonly string[]): string[] {
  const fitting: string[] = [];
  for (const [entityId, facts] of index.factsOfPlayer) {
    if (cardIds.every((cardId) => facts.has(cardId))) fitting.push(entityId);
  }
  return fitting;
}

/** One card of a stack checked for one player: ✓ with its evidence, or ✗ (08 §20.3). */
export interface PressCardCheck {
  cardId: string;
  fits: boolean;
  evidence: LocalizedText | null;
}

/** The ✓ or ✗ of every card for one player, in stack order; a player without facts fits none. */
export function checkCardsOfPlayer(
  index: PressFactsIndex,
  entityId: string,
  cardIds: readonly string[],
): PressCardCheck[] {
  const facts = index.factsOfPlayer.get(entityId);
  return cardIds.map((cardId) => {
    const evidence = facts?.get(cardId) ?? null;
    return { cardId, fits: evidence !== null, evidence };
  });
}
