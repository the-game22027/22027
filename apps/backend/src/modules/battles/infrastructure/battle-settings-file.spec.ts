import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { InvalidBattleSettingsError, loadBattleSettingsFile } from './battle-settings-file';

const DEV_FILE = join(process.cwd(), 'config/battles.dev.json');

const writeVariant = (change: (json: Record<string, unknown>) => void): string => {
  const json = JSON.parse(readFileSync(DEV_FILE, 'utf8')) as Record<string, unknown>;
  change(json);
  const path = join(mkdtempSync(join(tmpdir(), 'battles-')), 'battles.json');
  writeFileSync(path, JSON.stringify(json));
  return path;
};

describe('the battle config file', () => {
  it('loads the shipped development file', () => {
    const settings = loadBattleSettingsFile(DEV_FILE, false);
    expect(settings.devOnly).toBe(true);
    expect(settings.gameTypes.BUZZER?.roundCount).toBeGreaterThan(0);
  });

  it('refuses placeholder values in production', () => {
    expect(() => loadBattleSettingsFile(DEV_FILE, true)).toThrow('devOnly');
  });

  it('names the exact problem in an invalid file', () => {
    const path = writeVariant((json) => {
      (json.engine as Record<string, unknown>).readyTimeoutMs = -1;
    });
    expect(() => loadBattleSettingsFile(path, false)).toThrow(InvalidBattleSettingsError);
    expect(() => loadBattleSettingsFile(path, false)).toThrow('engine.readyTimeoutMs');
  });

  it('refuses typo tolerance steps that do not go up by letter count', () => {
    const path = writeVariant((json) => {
      (json.answers as Record<string, unknown>).typoTolerance = [
        { fromLetters: 8, edits: 2 },
        { fromLetters: 4, edits: 1 },
      ];
    });
    expect(() => loadBattleSettingsFile(path, false)).toThrow('answers.typoTolerance');
  });

  it('needs the rock-paper-scissors timers and a rule for later rounds when a game type has a first mover', () => {
    const grid = (json: Record<string, unknown>) => (json.gameTypes as Record<string, Record<string, unknown>>)['GRID'];
    const withoutRps = writeVariant((json) => {
      delete grid(json)['rps'];
    });
    expect(() => loadBattleSettingsFile(withoutRps, false)).toThrow('gameTypes.GRID.rps');
    const withoutLaterRounds = writeVariant((json) => {
      Object.assign(grid(json), { firstMover: 'RANDOM' });
      delete grid(json)['firstMoverAfterRound1'];
    });
    expect(() => loadBattleSettingsFile(withoutLaterRounds, false)).toThrow('gameTypes.GRID.firstMoverAfterRound1');
    const duelEachRoundWithoutDuel = writeVariant((json) => {
      Object.assign(grid(json), { firstMover: 'RANDOM', firstMoverAfterRound1: 'RPS_EACH_ROUND' });
    });
    expect(() => loadBattleSettingsFile(duelEachRoundWithoutDuel, false)).toThrow(
      'RPS_EACH_ROUND needs firstMover RPS',
    );
  });

  it('refuses a random pool that cannot make a match: a game twice, a rooms-only game, more segments than games', () => {
    const withPool = (pool: { gameType: string; roundCount: number }[], count: number) =>
      writeVariant((json) => {
        (json.matchmaking as Record<string, unknown>).segments = { count, pool };
      });
    expect(() =>
      loadBattleSettingsFile(
        withPool(
          [
            { gameType: 'BUZZER', roundCount: 1 },
            { gameType: 'BUZZER', roundCount: 2 },
          ],
          1,
        ),
        false,
      ),
    ).toThrow('BUZZER: listed twice');
    expect(() => loadBattleSettingsFile(withPool([{ gameType: 'IMPOSTER', roundCount: 1 }], 1), false)).toThrow(
      'IMPOSTER: not played by 2',
    );
    expect(() => loadBattleSettingsFile(withPool([{ gameType: 'GRID', roundCount: 1 }], 2), false)).toThrow(
      'matchmaking.segments.count',
    );
  });

  it('refuses unknown keys, so a typo cannot silently fall back to nothing', () => {
    const path = writeVariant((json) => {
      json.matchmakng = {};
    });
    expect(() => loadBattleSettingsFile(path, false)).toThrow('matchmakng');
  });
});
