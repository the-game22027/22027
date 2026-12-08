import type { GameType, TypedAnswerRules } from '@modules/question-bank';
import type { PlayerCount, RoomSegmentLimits } from '../domain/rooms/room-rules';
import type { LeaderboardPointsRule } from '../domain/leaderboard-points';
import type { BotProfile } from '../domain/bots/reveal-and-buzz-bot';
import type { FirstMoverAfterRound1, FirstMoverMethod } from '../domain/first-mover/next-first-mover';
import type { BridgeWrongLine } from '../domain/games/bridge-rules';
import type { GridConfig } from '../domain/games/grid-rules';
import type { OneTwoPassType } from '../domain/games/one-two-rules';
import type { ExclusivePoints } from '../domain/games/exclusive-score';
import type { ForgedBotSettings } from '../domain/bots/forged-bot';
import type { ForgedConfig } from '../domain/games/forged-rules';
import type { RadarConfig } from '../domain/games/radar-rules';
import type { RevealAndBuzzConfig } from '../domain/games/reveal-and-buzz-rules';
import type { SiegeConfig } from '../domain/games/siege-rules';
import type { ThreadTimeUp } from '../domain/games/thread-rules';
import type { WhoHoldsConditionConfig } from '../domain/games/who-holds-conditions';

export const BATTLE_SETTINGS = Symbol('BATTLE_SETTINGS');

/** Game types played with the reveal-and-buzz rules (08 §3.1). */
export type RevealGameType = 'BUZZER' | 'CAREER' | 'WHO_IS_PLAYER';

/** Who moves first (08 §9.1, ADR-0023). */
export interface FirstMoverSettings {
  firstMover: FirstMoverMethod;
  /** DEC-71: who starts rounds 2+. Required unless `firstMover` is NONE. */
  firstMoverAfterRound1?: FirstMoverAfterRound1;
  /** Required when `firstMover` is RPS. `revealMs`: how long a result shows before the next attempt or round. */
  rps?: { pickMs: number; maxReplays: number; revealMs: number; botPickDelayMs: { min: number; max: number } };
}

interface CommonGameSettings extends FirstMoverSettings {
  enabled: boolean;
  roundCount: number;
  /**
   * null = any difficulty. Seen questions are skipped by the engine, not by config (DEC-44). `followsRoomLevel`
   * false: a room's level is ignored and these difficulties always apply (IMPOSTER, 08 §18.7); missing = true.
   */
  selection: { difficulties: number[] | null; followsRoomLevel?: boolean };
  /** The battle ends as soon as a score reaches this (08 §11.7); `roundCount` is then only the most rounds. */
  targetScore?: number | null;
  /** Players in a room (08 §18.1). Missing: a duel, exactly 2. */
  players?: PlayerCount;
  /** True: rooms only, never matchmaking or singleGameQueues (08 §24.1, ADR-0038). */
  roomsOnly?: boolean;
  /** True: cannot be combined with other games in one room's segment list (ADR-0038). */
  playsAlone?: boolean;
  /** Reuses another game type's content pool lines (e.g. WHO_HOLDS -> RADAR, ADR-0038). */
  contentGameType?: GameType;
}

/** Difficulty levels a room's host picks from (ADR-0020); `MIXED` is no filter. */
export const ROOM_DIFFICULTY_LEVELS = ['MIXED', 'EASY', 'MEDIUM', 'HARD'] as const;
export type RoomDifficultyLevel = (typeof ROOM_DIFFICULTY_LEVELS)[number];

/** Private rooms (03 §3.4). Every value is configuration (DEC-38, DEC-42, DEC-64). */
export interface RoomSettings {
  maxPlayers: number;
  /** A room with no activity for this long closes. */
  idleMs: number;
  /** Which question difficulties each level plays. */
  difficultyLevels: Record<Exclude<RoomDifficultyLevel, 'MIXED'>, number[]>;
  /** What the host may put in the segment list (08 §19.4, DEC-87 c). */
  segments: RoomSegmentLimits;
  /** How many topics a room may filter on at once (08 §8.1, DEC-64). */
  maxTopics: number;
  /** In-app invites (03 §3.6, DEC-90): how long one waits, and how many ids one request may invite. */
  invites: { ttlMs: number; maxPerRequest: number };
}

/** The `GRID` section of the battle config (08 §6). */
export interface GridGameSettings extends CommonGameSettings, Omit<GridConfig, 'latencyGraceMs'> {
  /** Content is picked only when every cell has at least this many valid players. */
  minAnswersPerCell: number;
  /** Show one valid player per empty cell when the round ends. */
  revealAnswersAtEnd: boolean;
}

/** The `SIEGE` section of the battle config (08 §25.8, DEC-100). Exactly 2 players. */
export interface SiegeGameSettings extends CommonGameSettings, Omit<SiegeConfig, 'latencyGraceMs'> {
  revealAnswersAtEnd: boolean;
  revealAnswersPerCell: number;
}

/** The `MINES` section of the battle config (08 §10.6). */
export interface MinesGameSettings extends CommonGameSettings {
  burying: { minesPerPlayer: number; ms: number; maxWrongTries: number };
  turnMs: number;
  maxTurns: number;
  hearts: number;
  /** DEC-72. */
  ownMine: 'REJECT' | 'COSTS_HEART';
  /** DEC-75: uses per player for the whole battle, and the turn time one use costs. */
  detector: { usesPerBattle: number; costMs: number };
  /** How many unsaid players of the category the round result shows. */
  revealAnswersAtEnd: number;
  showWrongAnswers: boolean;
  points: { roundWin: number; roundDraw: number; perSafeAnswer: number };
}

/** The `AUCTION` section of the battle config (08 §11.6). */
export interface AuctionGameSettings extends CommonGameSettings {
  pickMs: number;
  /** DEC-76: `minOpeningBid`. */
  bidding: { turnMs: number; minOpeningBid: number };
  proof: { ms: number; maxWrong: number };
  /** DEC-77. */
  allIn: { maxWrong: number };
  /** DEC-76: `names`. */
  steal: { ms: number; names: number };
  showWrongAnswers: boolean;
  points: { roundWin: number; allInWin: number };
}

/** The `HEX` section of the battle config (08 §13.7). The board size comes with the content. */
export interface HexGameSettings extends CommonGameSettings {
  pickMs: number;
  answerMs: number;
  lockoutMs: number[];
  clear: { usesPerBattle: number };
  /** DEC-79. */
  maxPicks: number;
  showWrongAnswers: boolean;
  points: { boardWin: number };
}

/** The `VAULT` section of the battle config (08 §12.6). The code has one answer (an integer) per question of the content. */
export interface VaultGameSettings extends CommonGameSettings {
  roundMs: number;
  lockoutMs: number[];
  /** DEC-78. */
  leaks: { firstAtMs: number; everyMs: number; max: number };
  points: { vaultOpened: number };
}

/** The `LINEUP` section of the battle config (08 §14.6). The XI and the shown names come with the content. */
export interface LineupGameSettings extends CommonGameSettings {
  roundMs: number;
  /** DEC-80. */
  lockoutMs: number[];
  hints: { firstAtMs: number; everyMs: number; max: number };
  /** DEC-80. */
  accuse: { perPlayer: number };
  showWrongAnswers: boolean;
  points: { correct: number; captain: number; accuseRight: number; accuseWrong: number };
}

/** The `ONE_TWO` section of the battle config (08 §15.6). The answers come from the link graph (ADR-0024). */
export interface OneTwoGameSettings extends CommonGameSettings {
  pickMs: number;
  answerMs: number;
  /** DEC-81. */
  offerCount: number;
  minAnswers: number;
  maxPasses: number;
  passTypes: OneTwoPassType[];
  showWrongAnswers: boolean;
  points: { rallyWin: number };
}

/** The `BRIDGE` section of the battle config (08 §16.6). The board size comes with the content; answers from the link graph. */
export interface BridgeGameSettings extends CommonGameSettings {
  /** DEC-85. */
  pickMs: number;
  answerMs: number;
  wrongLine: BridgeWrongLine;
  /** The first season of the club goals behind the answers, shown on the board (DEC-85), e.g. `2012-13`. */
  goalsSince: string;
  showWrongAnswers: boolean;
  points: { square: number };
}

/**
 * The `HIGH_PRESS` section of the battle config (08 §20.8, DEC-89). The cards and who fits them come from the
 * player facts (ADR-0027); which cards exist and who is eligible is the bundle's, not this config's.
 */
export interface HighPressGameSettings extends CommonGameSettings {
  turnMs: number;
  proveMs: number;
  maxDepth: number;
  cardsPerTurn: number;
  /** `pots[d - 1]` is the pot at depth `d` (DEC-89 b). */
  pots: number[];
  /** DEC-89 c. */
  claimsPerRound: number;
  claimMinDepth: number;
  /** Hidden tiers (08 §20.2): `wideFrom`+ players fit is wide, `tightFrom` to `wideFrom − 1` tight, fewer razor. */
  tiers: { wideFrom: number; tightFrom: number };
  maxClubCards: number;
  /** `BATTLE`: a name used in a proof cannot be used again in the battle; `ROUND`: only in its round. */
  burnScope: 'BATTLE' | 'ROUND';
  turnTimeout: 'OPPONENT_WINS_POT' | 'NOBODY_WINS_POT';
  /** Best-known unburned players who fitted, shown after the round (08 §20.3). */
  revealExamples: number;
  showWrongAnswers: boolean;
  /** How the bot plays (08 §20.7); how much it knows comes from its profile. */
  bot: { challengeChance: number; claimFromPot: number; bluffChance: number };
}

/** The `WHO_HOLDS` section of the battle config (08 §24.7, DEC-97, ADR-0038). Rooms only, plays alone. */
export interface WhoHoldsGameSettings extends CommonGameSettings {
  roomsOnly: boolean;
  playsAlone: boolean;
  contentGameType: GameType;
  pickMs: number;
  chooseMs: number;
  repickMs: number;
  flipMs: number;
  survivalGraceMs: number;
  wrongLockMs: number;
  maxMatchMs: number;
  points: { rightGuess: number; survived: number };
  starAt: number;
  showWrongGuesses: boolean;
  conditions: WhoHoldsConditionConfig;
}

/** The `EXCLUSIVE` section of the battle config (08 §23.6, DEC-94). Rooms only: no bot, no matchmaking. */
export interface ExclusiveGameSettings extends CommonGameSettings {
  oneRoundPerPlayer: boolean;
  pickMs: number;
  writeMs: number;
  slots: number;
  readSlot: number;
  readsPerRound: number;
  points: ExclusivePoints;
  /** DEC-94 c: the captain picks on each list's answer count. */
  showAnswerCount: boolean;
  /** Names nobody wrote that the reveal lists at the end. */
  revealUnsaid: number;
  /** The app plays one row every `revealStepMs`, then holds `revealHoldMs` before the next round (08 §23.1 step 4). */
  revealStepMs: number;
  revealHoldMs: number;
  showWrongAnswers: boolean;
}

/**
 * The `RADAR` section of the battle config (08 §22.7, DEC-93). The players and their facts come from the radar
 * profiles of the bundle; who is dealt is the bundle's, not this config's.
 */
export interface RadarGameSettings extends CommonGameSettings, Omit<RadarConfig, 'latencyGraceMs'> {
  cardsPerDeal: number;
  /** Cuts of the pool, best known first, so each deal has an easy, a medium and a hard card (08 §22.5). */
  deal: { bands: number[] };
  scoutsPerBattle: number;
  /** DEC-93 (a): the opponent's readings as colours, or only the guess count. */
  rivalReading: 'COLOURS' | 'COUNT';
  /** How the bot plays (08 §22.6); how much it knows comes from its profile. */
  bot: {
    hideHardestChance: number;
    consistentChance: number;
    guessEveryMs: { min: number; max: number };
    fastGuessMs: number;
  };
}

/** The `FORGED` section of the battle config (08 §26.8). The cards come with the content, two per line. */
export interface ForgedGameSettings extends CommonGameSettings, Omit<ForgedConfig, 'latencyGraceMs'> {
  /** Uses of each tool per battle (DEC-99 f). */
  tools: { cleanBluff: number; lens: number };
  bot: ForgedBotSettings;
}

/** The `THREAD` section of the battle config (08 §17.6). The rooms come with the content. */
export interface ThreadGameSettings extends CommonGameSettings {
  /** DEC-86. */
  roundMs: number;
  lockoutMs: number[];
  hint: { afterMs: number };
  jump: { perThread: number };
  timeUp: ThreadTimeUp;
  showWrongAnswers: boolean;
  points: { thread: number };
}

/** The `IMPOSTER` section of the battle config (08 §18.6). Rooms only: no bot, no matchmaking. */
export interface ImposterGameSettings extends CommonGameSettings {
  /** True: one round per player so everyone is imposter once, `roundCount` the most (DEC-58). */
  oneRoundPerPlayer: boolean;
  clueRounds: number;
  clueMs: number;
  maxClueLength: number;
  voteMs: number;
  guessMs: number;
  tieIsCatch: boolean;
  points: { rightVote: number; onlyRightVote: number; perMissedVote: number; rightGuess: number };
}

/** One reveal-and-buzz game type's section of the battle config (08 §6). */
export interface RevealGameSettings extends CommonGameSettings, Omit<RevealAndBuzzConfig, 'latencyGraceMs'> {
  /** CAREER only: show the years of each spell (08 §3.1). */
  showYears?: boolean;
}

/** The battle config file (ADR-0018), validated at boot. Every value is configuration, most are still open. */
export interface BattleSettings {
  /** True for placeholder values; production refuses to start with them. */
  devOnly: boolean;
  engine: {
    readyTimeoutMs: number;
    latencyGraceMs: number;
    betweenRoundsMs: number;
    /** The pause after `segment:end` before the next segment starts (08 §19.1). */
    betweenSegmentsMs: number;
    reconnectGraceMs: number;
    /**
     * How long the battle waits for every player's «نكمل» between rounds and segments (08 §2.5, DEC-107). Absent:
     * the fixed pause only.
     */
    continueTimeoutMs?: number;
  };
  /** How a segment's places become place points (08 §19.2, DEC-87 b). */
  segments: { pointsPerPlayerBeaten: number };
  /** How often the matcher pairs tickets, and how long a disconnected player keeps their ticket (03 §3.3). */
  matchmaking: {
    botFallbackAfterMs: number;
    tickMs: number;
    queueDisconnectGraceMs: number;
    /**
     * Also a queue per game type, joined by naming the game: for development, tests and playtesting one game.
     * Production sets false: players only join the one random queue (08 §19.3).
     */
    singleGameQueues: boolean;
    /** The random match (08 §19.3, DEC-87 a): `count` segments drawn from `pool`, no game twice. */
    segments: { count: number; pool: { gameType: GameType; roundCount: number }[] };
  };
  bots: { profiles: Record<string, BotProfile> };
  /** How typed text is judged, for every game type (08 §5.3, DEC-55). */
  answers: TypedAnswerRules;
  rooms: RoomSettings;
  gameTypes: Partial<Record<RevealGameType, RevealGameSettings>> & {
    GRID?: GridGameSettings;
    MINES?: MinesGameSettings;
    AUCTION?: AuctionGameSettings;
    VAULT?: VaultGameSettings;
    HEX?: HexGameSettings;
    LINEUP?: LineupGameSettings;
    ONE_TWO?: OneTwoGameSettings;
    BRIDGE?: BridgeGameSettings;
    THREAD?: ThreadGameSettings;
    IMPOSTER?: ImposterGameSettings;
    HIGH_PRESS?: HighPressGameSettings;
    RADAR?: RadarGameSettings;
    EXCLUSIVE?: ExclusiveGameSettings;
    WHO_HOLDS?: WhoHoldsGameSettings;
    FORGED?: ForgedGameSettings;
    SIEGE?: SiegeGameSettings;
  };
}

export type GameSettings =
  | RevealGameSettings
  | GridGameSettings
  | MinesGameSettings
  | AuctionGameSettings
  | VaultGameSettings
  | HexGameSettings
  | LineupGameSettings
  | OneTwoGameSettings
  | BridgeGameSettings
  | ThreadGameSettings
  | ImposterGameSettings
  | HighPressGameSettings
  | RadarGameSettings
  | ExclusiveGameSettings
  | WhoHoldsGameSettings
  | ForgedGameSettings
  | SiegeGameSettings;

/** How many players a game type takes in a room (08 §18.1): a duel unless its config says otherwise. */
export function findPlayerCount(game: GameSettings): PlayerCount {
  return game.players ?? { min: 2, max: 2 };
}

/** How many rounds a battle of `playerCount` players plays: one per player when the game says so (08 §18.2 step 8). */
export function findRoundCountForPlayers(game: GameSettings, playerCount: number): number {
  return 'oneRoundPerPlayer' in game && game.oneRoundPerPlayer
    ? Math.min(playerCount, game.roundCount)
    : game.roundCount;
}

/**
 * The rounds a segment plays (08 §19.4): the host's count, or the game's official one when none was chosen. A game
 * with `oneRoundPerPlayer` (IMPOSTER) never plays more rounds than players, whatever the host chose, so nobody is
 * the imposter twice before everyone had a turn.
 */
export function findSegmentRoundCount(game: GameSettings, playerCount: number, chosen: number | null): number {
  const official = findRoundCountForPlayers(game, playerCount);
  if (chosen === null) return official;
  return 'oneRoundPerPlayer' in game && game.oneRoundPerPlayer ? Math.min(chosen, playerCount) : chosen;
}

/** Whether a game type can be played 1v1 in matchmaking: rooms-only games need more than two players (08 §18.1, §24.1). */
export function isPlayableInMatchmaking(game: GameSettings): boolean {
  return game.enabled && game.roomsOnly !== true && findPlayerCount(game).min <= 2;
}

/** The config of a game type, or undefined when it has none. */
export function findGameSettings(settings: BattleSettings, gameType: string): GameSettings | undefined {
  return (settings.gameTypes as Partial<Record<string, GameSettings>>)[gameType];
}

/** One segment of a battle as it was created: its game, how many rounds it plays, its game config (08 §19.1). */
export interface BattleSegmentSnapshot {
  segmentNo: number;
  gameType: GameType;
  roundCount: number;
  game: GameSettings;
}

/** The part of the settings a battle keeps for its whole life (battles.config). */
export interface BattleConfigSnapshot {
  /** At least one; a one-game battle has one segment. */
  segments: BattleSegmentSnapshot[];
  engine: BattleSettings['engine'];
  pointsPerPlayerBeaten: number;
  answers: TypedAnswerRules;
  botProfile: string | null;
  /** Seeds the bot's random source, so a bot battle replays identically. */
  seed: number;
  /** This battle's mode section of the BATTLE rule set active at creation; null when none was (08 §6.1). */
  leaderboardPoints: { ruleSetId: string; rule: LeaderboardPointsRule } | null;
  /** A room battle's filters when it started (08 §8.1); missing on random battles and on battles before P8c. */
  roomFilters?: { topics: string[]; difficulties: number[] | null };
}
