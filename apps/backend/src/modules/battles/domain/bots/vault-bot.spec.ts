import { SeededRandom } from '../random-source';
import { buildVaultBotGuesses } from './vault-bot';

describe('vault bot guesses (08 §12.5)', () => {
  it('guesses a shirt number from 1 to 30 and anything else from 0 to 9, each value once', () => {
    const shirt = buildVaultBotGuesses('SHIRT_NUMBER', new SeededRandom(7));
    expect([...shirt].sort((a, b) => a - b)).toEqual(Array.from({ length: 30 }, (_, index) => index + 1));
    const goals = buildVaultBotGuesses('TEAM_GOALS', new SeededRandom(7));
    expect([...goals].sort((a, b) => a - b)).toEqual([0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
  });

  it('shuffles with the battle seed, so a replay guesses in the same order', () => {
    expect(buildVaultBotGuesses('TEAM_GOALS', new SeededRandom(42))).toEqual(
      buildVaultBotGuesses('TEAM_GOALS', new SeededRandom(42)),
    );
    expect(buildVaultBotGuesses('TEAM_GOALS', new SeededRandom(42))).not.toEqual(
      buildVaultBotGuesses('TEAM_GOALS', new SeededRandom(43)),
    );
  });

  it('never guesses an answer outside the plausible range: a shirt number 99 stays unknown to it', () => {
    expect(buildVaultBotGuesses('SHIRT_NUMBER', new SeededRandom(1))).not.toContain(99);
  });
});
