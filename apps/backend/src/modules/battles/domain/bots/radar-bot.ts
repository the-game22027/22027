import type { RandomSource } from '../random-source';
import {
  isCandidateConsistentWithReading,
  type RadarProfile,
  type RadarReadingConfig,
  type RadarTile,
} from '../games/radar-reading';

/** One of the bot's guesses with the reading it got, which narrows what it tries next. */
export interface RadarBotGuess {
  guessed: RadarProfile;
  tiles: readonly RadarTile[];
}

/**
 * The players this bot knows (08 §22.6): the pool is cut into five fame bands, best known first, and the bot knows
 * each player of band `b` with `knowsByDifficulty[b]`. Drawn once per round from the seed; it never reads the hidden player.
 */
export function drawKnownRadarPlayers(
  pool: readonly RadarProfile[],
  knowsByDifficulty: readonly number[],
  random: RandomSource,
): RadarProfile[] {
  const bandCount = knowsByDifficulty.length;
  return pool.filter((_, index) => {
    const band = Math.min(bandCount - 1, Math.floor((index / pool.length) * bandCount));
    return random.next() < (knowsByDifficulty[band] ?? 0);
  });
}

/** Which of its cards the bot hides: the hardest (last, least known) with `hardestChance`, else any. */
export function chooseRadarBotCard(cardCount: number, hardestChance: number, random: RandomSource): number {
  if (cardCount <= 1) return 0;
  return random.next() < hardestChance ? cardCount - 1 : Math.floor(random.next() * cardCount);
}

/**
 * The bot's next guess: with `consistentChance` a known player that would have given exactly the readings it already
 * has, otherwise any known player it has not tried. Null when it knows nobody new.
 */
export function chooseRadarBotGuess(
  known: readonly RadarProfile[],
  history: readonly RadarBotGuess[],
  config: RadarReadingConfig,
  consistentChance: number,
  random: RandomSource,
): RadarProfile | null {
  const untried = known.filter((player) => !history.some((guess) => guess.guessed.entityId === player.entityId));
  if (untried.length === 0) return null;
  const consistent = untried.filter((candidate) =>
    history.every((guess) => isCandidateConsistentWithReading(candidate, guess.guessed, guess.tiles, config)),
  );
  const choices = consistent.length > 0 && random.next() < consistentChance ? consistent : untried;
  return choices[Math.floor(random.next() * choices.length)] ?? null;
}
