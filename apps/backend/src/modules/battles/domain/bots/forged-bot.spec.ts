import { finalCard } from '../games/forged-card.fixtures';
import { ForgedRules, type ForgedRoundState } from '../games/forged-rules';
import { isRejection } from '../games/game-rules';
import { SeededRandom } from '../random-source';
import { chooseForgedBotVerdict, type ForgedBotSettings } from './forged-bot';

const settings: ForgedBotSettings = {
  forgeWeights: { GOALS: 0.4, LINEUP: 0.5, CAPTAIN: 0.1 },
  findChance: { GOALS: 1, LINEUP: 1, CAPTAIN: 1 },
  cleanBluffChance: 0.3,
};
const rules = new ForgedRules({
  forgeMs: 25_000,
  investigateMs: 35_000,
  latencyGraceMs: 0,
  points: { foundAndNamed: 3, foundOnly: 1, fooled: 2, cleanCalled: 3 },
  autoForgeWeights: { GOALS: 1, LINEUP: 1, CAPTAIN: 1 },
});
const tools = { cleanBluff: 1, lens: 1 };

/** The human (P1) swapped h4 for hBench on the bot's card; the bot forged nothing yet. */
function investigating(): ForgedRoundState {
  const now = new Date(0);
  const start = rules.startRound(
    1,
    ['P1', 'BOT'],
    { P1: finalCard(), BOT: finalCard() },
    { P1: tools, BOT: tools },
    now,
  );
  const one = rules.handleCommand(start.state, 'P1', { type: 'FORGE_LIE', slotId: 'H4', lieId: 'hBench' }, now);
  if (isRejection(one)) throw new Error(one.code);
  const two = rules.handleCommand(one.state, 'BOT', { type: 'FORGE_CLEAN' }, now);
  if (isRejection(two)) throw new Error(two.code);
  return two.state;
}

describe('the FORGED bot (08 §26.7)', () => {
  it('finds the forged slot and names the truth when it knows the match', () => {
    const verdict = chooseForgedBotVerdict(investigating(), 'BOT', settings, 1, new SeededRandom(3));
    expect(verdict).toEqual({ type: 'ACCUSE', slotId: 'H4', truthId: 'h4' });
  });

  it('guesses when it does not know the match', () => {
    const verdicts = Array.from({ length: 20 }, (_, seed) =>
      chooseForgedBotVerdict(investigating(), 'BOT', settings, 0, new SeededRandom(seed)),
    );
    expect(verdicts.some((verdict) => verdict.type === 'CALL_CLEAN')).toBe(true);
    expect(
      verdicts.every(
        (verdict) => verdict.type === 'CALL_CLEAN' || (verdict.type === 'ACCUSE' && verdict.truthId === null),
      ),
    ).toBe(true);
  });

  it('forges a legal lie with its own weights', () => {
    const now = new Date(0);
    const start = rules.startRound(
      1,
      ['P1', 'BOT'],
      { P1: finalCard(), BOT: finalCard() },
      { P1: tools, BOT: tools },
      now,
    );
    const forge = rules.pickAutoForge(start.state, 'BOT', new SeededRandom(5), settings.forgeWeights);
    expect(forge?.kind).toBe('LIE');
    if (forge?.kind !== 'LIE') return;
    const accepted = rules.handleCommand(
      start.state,
      'BOT',
      { type: 'FORGE_LIE', slotId: forge.slotId, lieId: forge.lieId },
      now,
    );
    expect(isRejection(accepted)).toBe(false);
  });
});
