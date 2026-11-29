import type { RandomSource } from '../random-source';
import { shufflePoolForDraw } from '../segments';

// The plausible values for a kind of vault question, as a fan who does not know the answer would guess them.
const GUESS_RANGE_BY_TEMPLATE: Readonly<Record<string, { from: number; to: number }>> = {
  SHIRT_NUMBER: { from: 1, to: 30 },
};
const DEFAULT_GUESS_RANGE = { from: 0, to: 9 };

/**
 * The guesses a bot tries, in order, for a vault slot it does not know (08 §12.5). Built from the question's template
 * only: a player reads the same question, so the bot learns nothing a human could not. It never takes the answer, so
 * a slot outside the plausible range (a shirt number 99) stays unknown to it, as it would to a fan.
 */
export function buildVaultBotGuesses(template: string, random: RandomSource): number[] {
  const { from, to } = GUESS_RANGE_BY_TEMPLATE[template] ?? DEFAULT_GUESS_RANGE;
  return shufflePoolForDraw(
    Array.from({ length: to - from + 1 }, (_, index) => from + index),
    random,
  );
}
