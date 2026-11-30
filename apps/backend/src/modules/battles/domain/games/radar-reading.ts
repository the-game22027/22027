/**
 * The radar reading of `RADAR` (الرادار, 08 §22.2): six tiles that compare a guessed player with the hidden one.
 * Pure functions over two profiles; the rules, the bot and the tests all use them.
 */

export type RadarAxis = 'NATION' | 'POSITION' | 'BORN' | 'UCL' | 'WORLD_CUP' | 'BALLON_DOR';
export type PositionLine = 'GK' | 'DEF' | 'MID' | 'FWD';
export type WorldCupStatus = 'CHAMPION' | 'PLAYED' | 'NEVER';

/** The six facts the radar compares (07 §5.4). Only players with every fact known are dealt or judged. */
export interface RadarProfile {
  entityId: string;
  /** A `COUNTRY` entity id of the catalog. */
  nation: string;
  continent: string;
  line: PositionLine;
  bornYear: number;
  uclTitles: number;
  worldCupStatus: WorldCupStatus;
  ballonDor: number;
}

export type TileState = 'HIT' | 'NEAR' | 'MISS';
export type TileArrow = 'UP' | 'DOWN';

/** A code the presentation translates (a nation entity id, a line, a World Cup status), or a number. */
export type AxisValue = { code: string } | { number: number };

export interface RadarTile {
  axis: RadarAxis;
  state: TileState;
  /** On number tiles only: `UP` when the hidden player's value is higher, `DOWN` when lower. */
  arrow: TileArrow | null;
  /** The guessed player's value. Only the guesser ever sees it. */
  value: AxisValue;
}

export interface RadarReadingConfig {
  axes: readonly RadarAxis[];
  near: { bornYears: number; titles: number };
}

const LINE_ORDER: readonly PositionLine[] = ['GK', 'DEF', 'MID', 'FWD'];

export function readAxisValue(profile: RadarProfile, axis: RadarAxis): AxisValue {
  switch (axis) {
    case 'NATION':
      return { code: profile.nation };
    case 'POSITION':
      return { code: profile.line };
    case 'BORN':
      return { number: profile.bornYear };
    case 'UCL':
      return { number: profile.uclTitles };
    case 'WORLD_CUP':
      return { code: profile.worldCupStatus };
    case 'BALLON_DOR':
      return { number: profile.ballonDor };
  }
}

function compareNumbers(axis: RadarAxis, guessed: number, hidden: number, near: number): RadarTile {
  const difference = hidden - guessed;
  return {
    axis,
    state: difference === 0 ? 'HIT' : Math.abs(difference) <= near ? 'NEAR' : 'MISS',
    arrow: difference > 0 ? 'UP' : difference < 0 ? 'DOWN' : null,
    value: { number: guessed },
  };
}

function compareAxis(guessed: RadarProfile, hidden: RadarProfile, axis: RadarAxis, config: RadarReadingConfig) {
  switch (axis) {
    case 'NATION': {
      const state: TileState =
        guessed.nation === hidden.nation ? 'HIT' : guessed.continent === hidden.continent ? 'NEAR' : 'MISS';
      return { axis, state, arrow: null, value: { code: guessed.nation } } satisfies RadarTile;
    }
    case 'POSITION': {
      const gap = Math.abs(LINE_ORDER.indexOf(guessed.line) - LINE_ORDER.indexOf(hidden.line));
      const state: TileState = gap === 0 ? 'HIT' : gap === 1 ? 'NEAR' : 'MISS';
      return { axis, state, arrow: null, value: { code: guessed.line } } satisfies RadarTile;
    }
    case 'BORN':
      return compareNumbers(axis, guessed.bornYear, hidden.bornYear, config.near.bornYears);
    case 'UCL':
      return compareNumbers(axis, guessed.uclTitles, hidden.uclTitles, config.near.titles);
    case 'WORLD_CUP': {
      const state: TileState = guessed.worldCupStatus === hidden.worldCupStatus ? 'HIT' : 'MISS';
      return { axis, state, arrow: null, value: { code: guessed.worldCupStatus } } satisfies RadarTile;
    }
    case 'BALLON_DOR':
      return compareNumbers(axis, guessed.ballonDor, hidden.ballonDor, config.near.titles);
  }
}

/** The tiles for one guess, in the configured axis order. */
export function readRadar(guessed: RadarProfile, hidden: RadarProfile, config: RadarReadingConfig): RadarTile[] {
  return config.axes.map((axis) => compareAxis(guessed, hidden, axis, config));
}

export function countHitTiles(tiles: readonly RadarTile[]): number {
  return tiles.filter((tile) => tile.state === 'HIT').length;
}

/** Whether a candidate would have produced exactly these tiles for this guess: how the bot narrows its search. */
export function isCandidateConsistentWithReading(
  candidate: RadarProfile,
  guessed: RadarProfile,
  tiles: readonly RadarTile[],
  config: RadarReadingConfig,
): boolean {
  const expected = readRadar(guessed, candidate, config);
  return expected.every((tile, index) => tile.state === tiles[index]?.state && tile.arrow === tiles[index]?.arrow);
}
