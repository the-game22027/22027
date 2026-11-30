import { SeededRandom } from '../random-source';
import { type RadarProfile, type RadarReadingConfig, readRadar } from '../games/radar-reading';
import { chooseRadarBotCard, chooseRadarBotGuess, drawKnownRadarPlayers } from './radar-bot';

const config: RadarReadingConfig = {
  axes: ['NATION', 'POSITION', 'BORN', 'UCL', 'WORLD_CUP', 'BALLON_DOR'],
  near: { bornYears: 2, titles: 1 },
};
const player = (index: number, fields: Partial<RadarProfile> = {}): RadarProfile => ({
  entityId: `p${index}`,
  nation: `n${index % 5}`,
  continent: index % 2 === 0 ? 'europe' : 'africa',
  line: (['GK', 'DEF', 'MID', 'FWD'] as const)[index % 4] ?? 'MID',
  bornYear: 1970 + index,
  uclTitles: index % 4,
  worldCupStatus: (['NEVER', 'PLAYED', 'CHAMPION'] as const)[index % 3] ?? 'NEVER',
  ballonDor: 0,
  ...fields,
});
const pool = Array.from({ length: 40 }, (_, index) => player(index));

describe('drawKnownRadarPlayers', () => {
  it('knows the well-known bands more than the deep ones', () => {
    const known = drawKnownRadarPlayers(pool, [1, 1, 0.5, 0, 0], new SeededRandom(3));
    const positions = known.map((card) => Number(card.entityId.slice(1)));
    expect(positions.filter((position) => position < 16)).toHaveLength(16);
    expect(positions.filter((position) => position >= 24)).toHaveLength(0);
  });
});

describe('chooseRadarBotCard', () => {
  it('hides the hardest card with the configured chance, any card otherwise', () => {
    expect(chooseRadarBotCard(3, 1, new SeededRandom(1))).toBe(2);
    const spread = new Set(
      Array.from({ length: 40 }, (_, seed) => chooseRadarBotCard(3, 0, new SeededRandom(seed + 1))),
    );
    expect(spread.size).toBeGreaterThan(1);
    expect(chooseRadarBotCard(1, 0.4, new SeededRandom(1))).toBe(0);
  });
});

describe('chooseRadarBotGuess', () => {
  const hidden = pool[17];
  const first = pool[3];
  const history = [{ guessed: first, tiles: readRadar(first, hidden, config) }];

  it('with a full chance picks only a player consistent with every reading it has', () => {
    for (let seed = 1; seed <= 20; seed += 1) {
      const guess = chooseRadarBotGuess(pool, history, config, 1, new SeededRandom(seed));
      expect(guess).not.toBeNull();
      const reading = readRadar(first, guess as RadarProfile, config);
      expect(reading.map((tile) => tile.state)).toEqual(history[0]?.tiles.map((tile) => tile.state));
    }
  });

  it('never repeats a guess and gives up when it knows nobody new', () => {
    const guess = chooseRadarBotGuess(pool, history, config, 0, new SeededRandom(4));
    expect(guess?.entityId).not.toBe(first.entityId);
    expect(chooseRadarBotGuess([first], history, config, 1, new SeededRandom(1))).toBeNull();
  });
});
