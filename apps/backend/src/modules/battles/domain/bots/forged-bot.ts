import type { RandomSource } from '../random-source';
import { findForgeableSlot, type ForgedPart } from '../games/forged-card';
import { findOpponentOf, type ForgedCommand, type ForgedRoundState, listAccusableSlotIds } from '../games/forged-rules';

/** How the bot plays مضروبة (08 §26.7); every number is configuration (DEC-99 g). */
export interface ForgedBotSettings {
  /** Which part the bot forges, by weight. */
  forgeWeights: Record<ForgedPart, number>;
  /** How often it finds a forged slot of each part, before its profile's knowledge. */
  findChance: Record<ForgedPart, number>;
  /** The chance it sends a card clean in a round while it still has the bluff. */
  cleanBluffChance: number;
}

/**
 * The bot's verdict on the card forged for it. It plays from the truth with probabilities, as every bot here does:
 * it finds the forged slot with `findChance[part] × knows`, then names the truth with `knows`; otherwise it accuses a
 * random slot or calls the card clean, half each. A clean card is called clean with `knows`.
 */
export function chooseForgedBotVerdict(
  state: ForgedRoundState,
  botId: string,
  settings: ForgedBotSettings,
  knows: number,
  random: RandomSource,
): ForgedCommand {
  const card = state.cards[botId];
  const forger = findOpponentOf(state, botId);
  const forge = forger ? state.forges[forger] : null;
  const guessAtRandom = (): ForgedCommand => {
    const ids = card ? listAccusableSlotIds(card) : [];
    const slotId = ids[Math.floor(random.next() * ids.length)];
    return random.next() < 0.5 || !slotId ? { type: 'CALL_CLEAN' } : { type: 'ACCUSE', slotId, truthId: null };
  };
  if (!card || !forge) return guessAtRandom();
  if (forge.kind === 'CLEAN') return random.next() < knows ? { type: 'CALL_CLEAN' } : guessAtRandom();
  const slot = findForgeableSlot(card, forge.slotId);
  if (!slot || random.next() >= settings.findChance[forge.part] * knows) return guessAtRandom();
  return { type: 'ACCUSE', slotId: slot.slotId, truthId: random.next() < knows ? slot.truthId : null };
}
