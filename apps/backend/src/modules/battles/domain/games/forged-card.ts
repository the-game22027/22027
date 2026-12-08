/**
 * A مضروبة match card and its slots (08 §26.2). Pure: the runner turns the stored card into this shape and judges
 * typed names; these functions say which names may be forged, against which squad a lie is judged, and what the
 * investigator's card looks like once the lie is in place.
 */

export type CardSide = 'HOME' | 'AWAY';
export type ForgedPart = 'GOALS' | 'LINEUP' | 'CAPTAIN';

export interface CardStarter {
  playerId: string;
  captain: boolean;
  /** `GK`, `DEF`, `MID` or `FWD`; a swapped starter must be replaced from the same line. */
  line?: string;
}

export interface CardGoal {
  team: CardSide;
  scorerId: string;
  assistId: string | null;
  ownGoal: boolean;
}

/** What the rules need of a card: who plays where (4 shown starters + unshown starters + bench), goals, captains. */
export interface MatchCard {
  /** The final score the header shows; it can be forged (slot `SC`). */
  score: { home: number; away: number };
  goals: CardGoal[];
  lineups: Record<
    CardSide,
    { starters: CardStarter[]; otherStarterIds?: string[]; benchIds: string[]; benchLines?: (string | null)[] }
  >;
}

/**
 * A forgeable name. Ids: `G<i>S` the scorer of goal i, `H<j>` / `A<j>` the home / away starter
 * j, `HC` / `AC` the home / away captain (08 §26.2).
 */
export interface CardSlot {
  slotId: string;
  part: ForgedPart;
  side: CardSide;
  /** The player the slot shows on the true card. */
  truthId: string;
}

/** The squad a lie is judged against (08 §26.3 step 2), and the players it may not be. */
export interface LieRule {
  squad: 'SQUAD' | 'BENCH' | 'STARTERS';
  side: CardSide;
  notIds: string[];
}

const starterPrefix = (side: CardSide) => (side === 'HOME' ? 'H' : 'A');
const captainSlotId = (side: CardSide) => (side === 'HOME' ? 'HC' : 'AC');

function findCaptainOf(card: MatchCard, side: CardSide): CardStarter | undefined {
  return card.lineups[side].starters.find((starter) => starter.captain);
}

/**
 * Every forgeable slot of a card, in reading order: goals, then each side's starters, then the captains. Own goals
 * and the captain's own starter slot are not forgeable (the armband is forged through the captain slot).
 */
/** The slot of the score; its lie and its truth are `home-away` texts such as `2-1` (the score is not a player). */
export const SCORE_SLOT_ID = 'SC';
const SCORE_TEXT = /^(\d{1,2})-(\d{1,2})$/;

export const formatScore = (score: { home: number; away: number }) => `${String(score.home)}-${String(score.away)}`;

/** The score a lie text says, or null when it is not `home-away` with one or two digits each. */
export function parseScore(text: string): { home: number; away: number } | null {
  const match = SCORE_TEXT.exec(text);
  return match ? { home: Number(match[1]), away: Number(match[2]) } : null;
}

export function listForgeableSlots(card: MatchCard): CardSlot[] {
  const slots: CardSlot[] = [{ slotId: SCORE_SLOT_ID, part: 'GOALS', side: 'HOME', truthId: formatScore(card.score) }];
  card.goals.forEach((goal, index) => {
    if (goal.ownGoal) return;
    slots.push({ slotId: `G${String(index)}S`, part: 'GOALS', side: goal.team, truthId: goal.scorerId });
    // The assister is not shown on the card and is never forged (product owner, 2026-12-07).
  });
  for (const side of ['HOME', 'AWAY'] as const) {
    card.lineups[side].starters.forEach((starter, index) => {
      if (starter.captain) return;
      slots.push({ slotId: `${starterPrefix(side)}${String(index)}`, part: 'LINEUP', side, truthId: starter.playerId });
    });
  }
  for (const side of ['HOME', 'AWAY'] as const) {
    const captain = findCaptainOf(card, side);
    if (captain) slots.push({ slotId: captainSlotId(side), part: 'CAPTAIN', side, truthId: captain.playerId });
  }
  return slots;
}

export function findForgeableSlot(card: MatchCard, slotId: string): CardSlot | undefined {
  return listForgeableSlots(card).find((slot) => slot.slotId === slotId);
}

/** True when `slotId` names the captain's own starter slot, which can never be swapped (08 §26.3). */
export function isCaptainStarterSlot(card: MatchCard, slotId: string): boolean {
  for (const side of ['HOME', 'AWAY'] as const) {
    const index = card.lineups[side].starters.findIndex((starter) => starter.captain);
    if (index >= 0 && slotId === `${starterPrefix(side)}${String(index)}`) return true;
  }
  return false;
}

/** Where a lie for this slot must come from (08 §26.3 step 2). */
export function findLieRule(slot: CardSlot): LieRule {
  switch (slot.part) {
    case 'GOALS':
      return { squad: 'SQUAD', side: slot.side, notIds: [slot.truthId] };
    case 'LINEUP':
      return { squad: 'BENCH', side: slot.side, notIds: [] };
    case 'CAPTAIN':
      return { squad: 'STARTERS', side: slot.side, notIds: [slot.truthId] };
  }
}

/**
 * The bench players who may replace the starter of `slot`: those of his line (08 §26.3), and those whose line is
 * unknown (an older bundle has none).
 */
export function listBenchOfSameLine(card: MatchCard, slot: CardSlot): string[] {
  const side = card.lineups[slot.side];
  const line = side.starters[Number(slot.slotId.slice(1))]?.line;
  if (!line) return side.benchIds;
  // A bench player whose line the source does not know is never shut out.
  return side.benchIds.filter((_, index) => {
    const benchLine = side.benchLines?.[index] ?? null;
    return benchLine === null || benchLine === line;
  });
}

/** The players a lie for this slot may be, on this card (the bot and the forge timeout pick from these). */
export function listLegalLies(card: MatchCard, slot: CardSlot): string[] {
  // Any other score is a legal lie, so there is no list to draw from: a timeout never forges the score.
  if (slot.slotId === SCORE_SLOT_ID) return [];
  const rule = findLieRule(slot);
  const { starters, otherStarterIds = [], benchIds } = card.lineups[rule.side];
  const starterIds = starters.map((starter) => starter.playerId);
  const pool =
    rule.squad === 'BENCH'
      ? listBenchOfSameLine(card, slot)
      : rule.squad === 'STARTERS'
        ? starterIds
        : [...starterIds, ...otherStarterIds, ...benchIds];
  return pool.filter((id) => !rule.notIds.includes(id));
}

/**
 * The card the investigator sees: the true card with one name changed. A swapped starter trades places with the
 * bench player, so the lie is never on the field and on the bench at once; a forged captain moves the armband.
 */
export function applyLieToCard(card: MatchCard, slot: CardSlot, lieId: string): MatchCard {
  const copy: MatchCard = {
    score: { ...card.score },
    goals: card.goals.map((goal) => ({ ...goal })),
    lineups: {
      HOME: {
        starters: card.lineups.HOME.starters.map((s) => ({ ...s })),
        otherStarterIds: [...(card.lineups.HOME.otherStarterIds ?? [])],
        benchIds: [...card.lineups.HOME.benchIds],
        ...(card.lineups.HOME.benchLines ? { benchLines: [...card.lineups.HOME.benchLines] } : {}),
      },
      AWAY: {
        starters: card.lineups.AWAY.starters.map((s) => ({ ...s })),
        otherStarterIds: [...(card.lineups.AWAY.otherStarterIds ?? [])],
        benchIds: [...card.lineups.AWAY.benchIds],
        ...(card.lineups.AWAY.benchLines ? { benchLines: [...card.lineups.AWAY.benchLines] } : {}),
      },
    },
  };
  if (slot.slotId === SCORE_SLOT_ID) {
    copy.score = parseScore(lieId) ?? copy.score;
    return copy;
  }
  const goalMatch = /^G(\d+)([SA])$/.exec(slot.slotId);
  if (goalMatch) {
    const goal = copy.goals[Number(goalMatch[1])];
    if (goal && goalMatch[2] === 'S') goal.scorerId = lieId;
    if (goal && goalMatch[2] === 'A') goal.assistId = lieId;
    return copy;
  }
  const side = copy.lineups[slot.side];
  if (slot.part === 'CAPTAIN') {
    for (const starter of side.starters) starter.captain = starter.playerId === lieId;
    return copy;
  }
  const index = Number(slot.slotId.slice(1));
  const starter = side.starters[index];
  if (starter) {
    side.benchIds = side.benchIds.map((id) => (id === lieId ? starter.playerId : id));
    starter.playerId = lieId;
  }
  return copy;
}
