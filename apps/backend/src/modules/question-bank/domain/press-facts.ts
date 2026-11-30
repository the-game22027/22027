import type { KnownEntity } from './answer-catalog';
import type { BundleRadarProfile } from './radar-profiles';

/** The groups of HIGH_PRESS constraint cards (08 §20.2). */
export const PRESS_CARD_GROUPS = ['ORIGIN', 'POSITION', 'ERA', 'CLUB', 'LEAGUE', 'HONOUR'] as const;
export type PressCardGroup = (typeof PRESS_CARD_GROUPS)[number];

/** A round's base card is broad: a club, a league or an honour (08 §20.1 step 1). */
export const PRESS_BASE_CARD_GROUPS: readonly PressCardGroup[] = ['CLUB', 'LEAGUE', 'HONOUR'];

/** Groups a player has at most one card of: one dominant position, one birth window (07 §5.5). */
const GROUPS_WITH_ONE_CARD_PER_PLAYER: readonly PressCardGroup[] = ['ERA', 'POSITION'];

/** One line of press-cards.jsonl (07 §5.4). */
export interface BundlePressCard {
  cardId: string;
  group: PressCardGroup;
  /** A country card's continent card; null otherwise. */
  parentCardId: string | null;
  labels: { en: string; ar: string };
  /** The club, league, country or competition the card is about; it need not be in the catalog. */
  entityRef: string | null;
}

/** One line of player-facts.jsonl (07 §5.4): the cards that are true for one catalog player. */
export interface BundlePlayerFact {
  externalRef: string;
  /** Well-known: decides which cards exist and feeds the dealer. The others only let a less known name win a proof. */
  eligible: boolean;
  cards: string[];
  evidence: Record<string, { en: string; ar: string }>;
  /** RADAR (08 §22.4): the six facts a reading compares; absent in bundles before dev-0017. */
  profile?: BundleRadarProfile;
}

/** The HIGH_PRESS files of a bundle: they replace the imported cards and facts as a whole (07 §5.5). */
export interface BundlePressFacts {
  cards: BundlePressCard[];
  facts: BundlePlayerFact[];
}

// Broken files can have thousands of problems; the first ones are enough to fix the pipeline.
const MAX_REPORTED_PRESS_PROBLEMS = 50;

/**
 * Problems of the cards and facts against each other and the catalog (07 §5.5): repeated ids, a parent that is not
 * a continent card, a fact card that does not exist, evidence that does not match the cards, two ERA or POSITION
 * cards for one player, a player who is not a catalog PLAYER.
 */
export function findPressFactsProblems(
  { cards, facts }: BundlePressFacts,
  findEntity: (externalRef: string) => KnownEntity | undefined,
): string[] {
  const problems: string[] = [];
  const cardById = new Map<string, BundlePressCard>();
  cards.forEach((card, index) => {
    if (cardById.has(card.cardId)) problems.push(`press-cards.jsonl line ${index + 1}: ${card.cardId} appears twice`);
    cardById.set(card.cardId, card);
  });
  cards.forEach((card, index) => {
    if (card.parentCardId === null) return;
    const where = `press-cards.jsonl line ${index + 1}`;
    const parent = cardById.get(card.parentCardId);
    if (card.group !== 'ORIGIN') problems.push(`${where}: only an ORIGIN card has a parent`);
    else if (!parent) problems.push(`${where}: parent ${card.parentCardId} is not a card`);
    else if (parent.group !== 'ORIGIN' || parent.parentCardId !== null) {
      problems.push(`${where}: parent ${card.parentCardId} must be an ORIGIN card without a parent`);
    }
  });

  const seenPlayers = new Set<string>();
  facts.forEach((fact, index) => {
    const where = `player-facts.jsonl line ${index + 1}`;
    if (seenPlayers.has(fact.externalRef)) problems.push(`${where}: ${fact.externalRef} appears twice`);
    seenPlayers.add(fact.externalRef);
    const entity = findEntity(fact.externalRef);
    if (!entity) problems.push(`${where}: ${fact.externalRef} is not in the answer catalog`);
    else if (entity.kind !== 'PLAYER')
      problems.push(`${where}: ${fact.externalRef} is a ${entity.kind}, expected PLAYER`);
    if (fact.cards.length === 0) problems.push(`${where}: a player needs at least one card`);
    if (new Set(fact.cards).size !== fact.cards.length) problems.push(`${where}: a card is listed twice`);
    const perGroup = new Map<PressCardGroup, number>();
    for (const cardId of fact.cards) {
      const card = cardById.get(cardId);
      if (!card) {
        problems.push(`${where}: card ${cardId} is not in press-cards.jsonl`);
        continue;
      }
      perGroup.set(card.group, (perGroup.get(card.group) ?? 0) + 1);
    }
    for (const group of GROUPS_WITH_ONE_CARD_PER_PLAYER) {
      if ((perGroup.get(group) ?? 0) > 1) problems.push(`${where}: a player has at most one ${group} card`);
    }
    const evidenceCards = Object.keys(fact.evidence).sort().join();
    if (evidenceCards !== [...fact.cards].sort().join()) {
      problems.push(`${where}: evidence must be given for exactly the player's cards`);
    }
  });
  if (problems.length <= MAX_REPORTED_PRESS_PROBLEMS) return problems;
  return [
    ...problems.slice(0, MAX_REPORTED_PRESS_PROBLEMS),
    `… and ${problems.length - MAX_REPORTED_PRESS_PROBLEMS} more HIGH_PRESS problems`,
  ];
}
