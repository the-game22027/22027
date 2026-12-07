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
}

export interface CardGoal {
  team: CardSide;
  scorerId: string;
  assistId: string | null;
  ownGoal: boolean;
}

/** What the rules need of a card: who plays where (4 shown starters + unshown starters + bench), goals, captains. */
export interface MatchCard {
  goals: CardGoal[];
  lineups: Record<CardSide, { starters: CardStarter[]; otherStarterIds?: string[]; benchIds: string[] }>;
}

/**
 * A forgeable name. Ids: `G<i>S` the scorer of goal i, `G<i>A` its assister, `H<j>` / `A<j>` the home / away starter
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
export function listForgeableSlots(card: MatchCard): CardSlot[] {
  const slots: CardSlot[] = [];
  card.goals.forEach((goal, index) => {
    if (goal.ownGoal) return;
    slots.push({ slotId: `G${String(index)}S`, part: 'GOALS', side: goal.team, truthId: goal.scorerId });
    if (goal.assistId !== null) {
      slots.push({ slotId: `G${String(index)}A`, part: 'GOALS', side: goal.team, truthId: goal.assistId });
    }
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

/** The players a lie for this slot may be, on this card (the bot and the forge timeout pick from these). */
export function listLegalLies(card: MatchCard, slot: CardSlot): string[] {
  const rule = findLieRule(slot);
  const { starters, otherStarterIds = [], benchIds } = card.lineups[rule.side];
  const starterIds = starters.map((starter) => starter.playerId);
  const pool =
    rule.squad === 'BENCH'
      ? benchIds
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
    goals: card.goals.map((goal) => ({ ...goal })),
    lineups: {
      HOME: {
        starters: card.lineups.HOME.starters.map((s) => ({ ...s })),
        otherStarterIds: [...(card.lineups.HOME.otherStarterIds ?? [])],
        benchIds: [...card.lineups.HOME.benchIds],
      },
      AWAY: {
        starters: card.lineups.AWAY.starters.map((s) => ({ ...s })),
        otherStarterIds: [...(card.lineups.AWAY.otherStarterIds ?? [])],
        benchIds: [...card.lineups.AWAY.benchIds],
      },
    },
  };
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
