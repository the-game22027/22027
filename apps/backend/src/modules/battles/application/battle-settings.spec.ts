import { loadBattleSettingsFile } from '../infrastructure/battle-settings-file';
import { findSegmentRoundCount } from './battle-settings';

const settings = loadBattleSettingsFile('config/battles.dev.json', false);

describe('the rounds a segment plays (08 §19.4)', () => {
  const buzzer = settings.gameTypes.BUZZER;
  const imposter = settings.gameTypes.IMPOSTER;
  if (!buzzer || !imposter) throw new Error('the dev config has BUZZER and IMPOSTER');

  it("plays the host's count, or the official one when the host chose none", () => {
    expect(findSegmentRoundCount(buzzer, 2, null)).toBe(buzzer.roundCount);
    expect(findSegmentRoundCount(buzzer, 2, 9)).toBe(9);
  });

  it('never gives IMPOSTER more rounds than players, even when the host asked for more', () => {
    expect(findSegmentRoundCount(imposter, 4, 12)).toBe(4);
    expect(findSegmentRoundCount(imposter, 4, 3)).toBe(3);
    expect(findSegmentRoundCount(imposter, 4, null)).toBe(Math.min(4, imposter.roundCount));
  });
});
