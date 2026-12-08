import { readFileSync } from 'node:fs';
import { z } from 'zod';
import { GAME_TYPES, type GameType } from '@modules/question-bank';
import { type BattleSettings, type GameSettings, findPlayerCount } from '../application/battle-settings';
import { ONE_TWO_PASS_TYPES } from '../domain/games/one-two-rules';

const positiveMs = z.number().int().positive();
const share = z.number().min(0).max(1);

const botProfile = z.strictObject({
  displayNames: z.strictObject({ en: z.string().min(1), ar: z.string().min(1) }),
  knowsAnswerByDifficulty: z.tuple([share, share, share, share, share]),
  guessChance: share,
  buzzAtShareOfSteps: z.strictObject({ min: share, max: share }).refine((range) => range.min <= range.max, 'min > max'),
  reactionDelayMs: z
    .strictObject({ min: z.number().int().nonnegative(), max: z.number().int().nonnegative() })
    .refine((range) => range.min <= range.max, 'min > max'),
  typingDelayMs: z
    .strictObject({ min: z.number().int().nonnegative(), max: z.number().int().nonnegative() })
    .refine((range) => range.min <= range.max, 'min > max'),
});

const delayRange = z
  .strictObject({ min: z.number().int().nonnegative(), max: z.number().int().nonnegative() })
  .refine((range) => range.min <= range.max, 'min > max');

// Checked against `firstMover` for every game type in settingsSchema (zod cannot extend a refined object).
const firstMoverFields = {
  firstMover: z.enum(['RPS', 'RANDOM', 'NONE']),
  firstMoverAfterRound1: z.enum(['ALTERNATE', 'LOSER_STARTS', 'RPS_EACH_ROUND']).optional(),
  rps: z
    .strictObject({
      pickMs: positiveMs,
      maxReplays: z.number().int().nonnegative(),
      revealMs: z.number().int().nonnegative(),
      botPickDelayMs: delayRange,
    })
    .optional(),
  // Players in a room (08 §18.1); `max: null` is the room's `maxPlayers`. Missing: a duel, exactly 2.
  players: z
    .strictObject({ min: z.number().int().min(2), max: z.number().int().min(2).nullable() })
    .refine((count) => count.max === null || count.min <= count.max, 'min > max')
    .optional(),
};

const revealGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  revealIntervalMs: positiveMs,
  resumeDelayMs: z.number().int().nonnegative(),
  answerWindowMs: positiveMs,
  finalWindowMs: positiveMs,
  attemptsPerPlayer: z.number().int().positive(),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ correct: z.number().int(), perUnrevealedStep: z.number().int(), wrong: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const gridGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  turnMs: positiveMs,
  attemptsPerTurn: z.number().int().positive(),
  skipsPerRound: z.number().int().nonnegative().nullable(),
  maxTurns: z.number().int().positive(),
  minAnswersPerCell: z.number().int().positive(),
  revealAnswersAtEnd: z.boolean(),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ roundWin: z.number().int(), roundDraw: z.number().int(), perCell: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const siegeGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable().optional(),
  players: z
    .strictObject({ min: z.number().int().min(2), max: z.number().int().min(2).nullable() })
    .refine((count) => count.max === null || count.min <= count.max, 'min > max')
    .optional(),
  turnMs: positiveMs,
  maxTurns: z.number().int().positive(),
  showWrongAnswers: z.boolean(),
  revealAnswersAtEnd: z.boolean(),
  revealAnswersPerCell: z.number().int().nonnegative(),
  points: z.strictObject({ roundWin: z.number().int(), roundDraw: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const minesGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  burying: z.strictObject({
    minesPerPlayer: z.number().int().positive(),
    ms: positiveMs,
    maxWrongTries: z.number().int().nonnegative(),
  }),
  turnMs: positiveMs,
  maxTurns: z.number().int().positive(),
  hearts: z.number().int().positive(),
  ownMine: z.enum(['REJECT', 'COSTS_HEART']),
  detector: z.strictObject({ usesPerBattle: z.number().int().nonnegative(), costMs: z.number().int().nonnegative() }),
  revealAnswersAtEnd: z.number().int().nonnegative(),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ roundWin: z.number().int(), roundDraw: z.number().int(), perSafeAnswer: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const auctionGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive(),
  pickMs: positiveMs,
  bidding: z.strictObject({ turnMs: positiveMs, minOpeningBid: z.number().int().positive() }),
  proof: z.strictObject({ ms: positiveMs, maxWrong: z.number().int().positive() }),
  allIn: z.strictObject({ maxWrong: z.number().int().positive() }),
  steal: z.strictObject({ ms: positiveMs, names: z.number().int().positive() }),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ roundWin: z.number().int(), allInWin: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const hexGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive(),
  pickMs: positiveMs,
  answerMs: positiveMs,
  lockoutMs: z.array(z.number().int().nonnegative()).min(1),
  clear: z.strictObject({ usesPerBattle: z.number().int().nonnegative() }),
  maxPicks: z.number().int().positive(),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ boardWin: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const vaultGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive(),
  roundMs: positiveMs,
  lockoutMs: z.array(z.number().int().nonnegative()).min(1),
  leaks: z.strictObject({ firstAtMs: positiveMs, everyMs: positiveMs, max: z.number().int().nonnegative() }),
  points: z.strictObject({ vaultOpened: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const lineupGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  roundMs: positiveMs,
  lockoutMs: z.array(z.number().int().nonnegative()).min(1),
  hints: z.strictObject({
    firstAtMs: positiveMs,
    everyMs: z.number().int().nonnegative(),
    max: z.number().int().nonnegative(),
  }),
  accuse: z.strictObject({ perPlayer: z.number().int().nonnegative() }),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({
    correct: z.number().int(),
    captain: z.number().int(),
    accuseRight: z.number().int(),
    accuseWrong: z.number().int(),
  }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const oneTwoGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive(),
  pickMs: positiveMs,
  answerMs: positiveMs,
  offerCount: z.number().int().positive(),
  minAnswers: z.number().int().positive(),
  maxPasses: z.number().int().positive(),
  passTypes: z.array(z.enum(ONE_TWO_PASS_TYPES)).min(1),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ rallyWin: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const bridgeGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable(),
  pickMs: positiveMs,
  answerMs: positiveMs,
  wrongLine: z.enum(['GREY_GIVES_SQUARES', 'GREY_GIVES_NOTHING']),
  goalsSince: z.string().regex(/^[0-9]{4}-[0-9]{2}$/),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ square: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const threadGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable(),
  roundMs: positiveMs,
  lockoutMs: z.array(z.number().int().nonnegative()).min(1),
  hint: z.strictObject({ afterMs: positiveMs }),
  jump: z.strictObject({ perThread: z.number().int().nonnegative() }),
  timeUp: z.enum(['HIGHER_ROOM_WINS', 'DRAW']),
  showWrongAnswers: z.boolean(),
  points: z.strictObject({ thread: z.number().int() }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const imposterGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  oneRoundPerPlayer: z.boolean(),
  targetScore: z.number().int().positive().nullable(),
  clueRounds: z.number().int().positive(),
  clueMs: positiveMs,
  maxClueLength: z.number().int().positive(),
  voteMs: positiveMs,
  guessMs: positiveMs,
  tieIsCatch: z.boolean(),
  points: z.strictObject({
    rightVote: z.number().int(),
    onlyRightVote: z.number().int(),
    perMissedVote: z.number().int(),
    rightGuess: z.number().int(),
  }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
    followsRoomLevel: z.boolean(),
  }),
});

const highPressGame = z
  .strictObject({
    ...firstMoverFields,
    enabled: z.boolean(),
    roundCount: z.number().int().positive(),
    targetScore: z.number().int().positive().nullable().optional(),
    turnMs: positiveMs,
    proveMs: positiveMs,
    maxDepth: z.number().int().min(2),
    cardsPerTurn: z.number().int().positive(),
    pots: z.array(z.number().int().nonnegative()).min(2),
    claimsPerRound: z.number().int().nonnegative(),
    claimMinDepth: z.number().int().min(1),
    tiers: z
      .strictObject({ wideFrom: z.number().int().min(3), tightFrom: z.number().int().min(2) })
      .refine((tiers) => tiers.tightFrom < tiers.wideFrom, 'tightFrom must be below wideFrom'),
    maxClubCards: z.number().int().positive(),
    burnScope: z.enum(['BATTLE', 'ROUND']),
    turnTimeout: z.enum(['OPPONENT_WINS_POT', 'NOBODY_WINS_POT']),
    revealExamples: z.number().int().nonnegative(),
    showWrongAnswers: z.boolean(),
    bot: z.strictObject({ challengeChance: share, claimFromPot: z.number().int().nonnegative(), bluffChance: share }),
    selection: z.strictObject({
      difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
    }),
  })
  .refine((game) => game.pots.length >= game.maxDepth, { message: 'one pot per depth', path: ['pots'] });

const exclusiveGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  oneRoundPerPlayer: z.boolean(),
  targetScore: z.number().int().positive().nullable().optional(),
  pickMs: positiveMs,
  writeMs: positiveMs,
  slots: z.number().int().min(1).max(5),
  readSlot: z.number().int().nonnegative(),
  readsPerRound: z.number().int().nonnegative(),
  points: z.strictObject({
    exclusive: z.number().int(),
    clash: z.number().int(),
    wrong: z.number().int(),
    readHit: z.number().int(),
    readMiss: z.number().int(),
  }),
  showAnswerCount: z.boolean(),
  revealUnsaid: z.number().int().nonnegative(),
  revealStepMs: z.number().int().nonnegative(),
  revealHoldMs: z.number().int().nonnegative(),
  showWrongAnswers: z.boolean(),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
    followsRoomLevel: z.boolean().optional(),
  }),
  players: z.strictObject({ min: z.number().int().min(3), max: z.number().int().min(3).nullable() }),
});

const radarAxis = z.enum(['NATION', 'POSITION', 'BORN', 'UCL', 'WORLD_CUP', 'BALLON_DOR']);

const radarGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable().optional(),
  cardsPerDeal: z.number().int().positive(),
  deal: z.strictObject({ bands: z.array(share) }),
  hideMs: positiveMs,
  huntMs: positiveMs,
  maxGuesses: z.number().int().positive(),
  axes: z
    .array(radarAxis)
    .min(1)
    .refine((axes) => new Set(axes).size === axes.length, 'an axis is listed twice'),
  near: z.strictObject({ bornYears: z.number().int().nonnegative(), titles: z.number().int().nonnegative() }),
  scoutsPerBattle: z.number().int().nonnegative(),
  rivalReading: z.enum(['COLOURS', 'COUNT']),
  noFindRule: z.enum(['MOST_HITS', 'DRAW']),
  points: z.strictObject({ roundWin: z.number().int() }),
  bot: z.strictObject({
    hideHardestChance: share,
    consistentChance: share,
    guessEveryMs: z
      .strictObject({ min: positiveMs, max: positiveMs })
      .refine((range) => range.min <= range.max, 'min > max'),
    fastGuessMs: positiveMs,
  }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const forgedParts = <T extends z.ZodType>(value: T) => z.strictObject({ GOALS: value, LINEUP: value, CAPTAIN: value });

const forgedGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable().optional(),
  forgeMs: positiveMs,
  investigateMs: positiveMs,
  points: z.strictObject({
    foundAndNamed: z.number().int(),
    foundOnly: z.number().int(),
    fooled: z.number().int(),
    cleanCalled: z.number().int(),
  }),
  autoForgeWeights: forgedParts(z.number().nonnegative()),
  tools: z.strictObject({ cleanBluff: z.number().int().nonnegative(), lens: z.number().int().nonnegative() }),
  bot: z.strictObject({
    forgeWeights: forgedParts(z.number().nonnegative()),
    findChance: forgedParts(share),
    cleanBluffChance: share,
  }),
  selection: z.strictObject({
    difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
  }),
});

const localizedLabel = z.strictObject({ ar: z.string().min(1), en: z.string().min(1) });

const whoHoldsGame = z.strictObject({
  ...firstMoverFields,
  enabled: z.boolean(),
  roomsOnly: z.boolean(),
  playsAlone: z.boolean(),
  roundCount: z.number().int().positive(),
  targetScore: z.number().int().positive().nullable().optional(),
  players: z
    .strictObject({ min: z.number().int().min(2), max: z.number().int().min(2).nullable() })
    .refine((count) => count.max === null || count.min <= count.max, 'min > max'),
  contentGameType: z.enum(GAME_TYPES),
  pickMs: positiveMs,
  chooseMs: positiveMs,
  repickMs: positiveMs,
  flipMs: positiveMs,
  survivalGraceMs: positiveMs,
  wrongLockMs: positiveMs,
  maxMatchMs: positiveMs,
  points: z.strictObject({ rightGuess: z.number().int().positive(), survived: z.number().int().positive() }),
  starAt: z.number().int().positive(),
  showWrongGuesses: z.boolean(),
  conditions: z.strictObject({
    kinds: z.array(z.string().min(1)).min(1),
    minPlayersPerPair: z.number().int().positive(),
    maxDrawTries: z.number().int().positive(),
    honourLabels: z.strictObject({
      'honour:world-cup-champion': localizedLabel,
      'honour:ucl-winner': localizedLabel,
      'honour:ballon-dor': localizedLabel,
    }),
  }),
  selection: z
    .strictObject({
      difficulties: z.array(z.number().int().min(1).max(5)).min(1).nullable(),
      followsRoomLevel: z.boolean().optional(),
    })
    .default({ difficulties: null, followsRoomLevel: false }),
});

const answers = z.strictObject({
  maxLength: z.number().int().positive(),
  typoTolerance: z
    .array(z.strictObject({ fromLetters: z.number().int().nonnegative(), edits: z.number().int().nonnegative() }))
    .min(1)
    .refine(
      (steps) => steps.every((step, index) => index === 0 || step.fromLetters > steps[index - 1].fromLetters),
      'steps must go up by fromLetters',
    ),
  singleWordMaxSharedBy: z.number().int().positive(),
});

const settingsSchema = z
  .strictObject({
    devOnly: z.boolean(),
    engine: z.strictObject({
      readyTimeoutMs: positiveMs,
      latencyGraceMs: z.number().int().nonnegative(),
      betweenRoundsMs: z.number().int().nonnegative(),
      betweenSegmentsMs: z.number().int().nonnegative(),
      reconnectGraceMs: positiveMs,
      continueTimeoutMs: positiveMs.optional(),
    }),
    segments: z.strictObject({
      pointsPerPlayerBeaten: z.number().int().positive(),
    }),
    matchmaking: z.strictObject({
      botFallbackAfterMs: z.number().int().nonnegative(),
      tickMs: positiveMs,
      queueDisconnectGraceMs: z.number().int().nonnegative(),
      singleGameQueues: z.boolean(),
      segments: z.strictObject({
        count: z.number().int().positive(),
        pool: z.array(z.strictObject({ gameType: z.enum(GAME_TYPES), roundCount: z.number().int().positive() })).min(1),
      }),
    }),
    bots: z.strictObject({
      profiles: z.record(z.string(), botProfile).refine((p) => Object.keys(p).length > 0, 'at least one'),
    }),
    answers,
    rooms: z.strictObject({
      maxPlayers: z.number().int().min(2),
      idleMs: positiveMs,
      difficultyLevels: z.strictObject({
        EASY: z.array(z.number().int().min(1).max(5)).min(1),
        MEDIUM: z.array(z.number().int().min(1).max(5)).min(1),
        HARD: z.array(z.number().int().min(1).max(5)).min(1),
      }),
      segments: z.strictObject({
        maxSegments: z.number().int().positive(),
        maxRoundsMultiplier: z.number().int().positive(),
        allowRepeats: z.boolean(),
      }),
      maxTopics: z.number().int().positive(),
      invites: z.strictObject({ ttlMs: positiveMs, maxPerRequest: z.number().int().positive() }),
    }),
    gameTypes: z.strictObject({
      BUZZER: revealGame.optional(),
      CAREER: revealGame.extend({ showYears: z.boolean() }).optional(),
      WHO_IS_PLAYER: revealGame.optional(),
      GRID: gridGame.optional(),
      MINES: minesGame.optional(),
      AUCTION: auctionGame.optional(),
      VAULT: vaultGame.optional(),
      HEX: hexGame.optional(),
      LINEUP: lineupGame.optional(),
      ONE_TWO: oneTwoGame.optional(),
      BRIDGE: bridgeGame.optional(),
      THREAD: threadGame.optional(),
      IMPOSTER: imposterGame.optional(),
      HIGH_PRESS: highPressGame.optional(),
      RADAR: radarGame.optional(),
      EXCLUSIVE: exclusiveGame.optional(),
      WHO_HOLDS: whoHoldsGame.optional(),
      FORGED: forgedGame.optional(),
      SIEGE: siegeGame.optional(),
    }),
  })
  .superRefine((settings, context) => {
    const { count, pool } = settings.matchmaking.segments;
    if (count > pool.length) {
      context.addIssue({ code: 'custom', path: ['matchmaking', 'segments', 'count'], message: 'more than the pool' });
    }
    for (const [index, { gameType }] of pool.entries()) {
      const game = (settings.gameTypes as Partial<Record<GameType, GameSettings>>)[gameType];
      const problem =
        pool.findIndex((entry) => entry.gameType === gameType) !== index
          ? 'listed twice'
          : !game?.enabled
            ? 'not enabled'
            : ('roomsOnly' in game && game.roomsOnly) || findPlayerCount(game).min > 2
              ? 'not played by 2'
              : null;
      if (problem) {
        context.addIssue({
          code: 'custom',
          path: ['matchmaking', 'segments', 'pool', index],
          message: `${gameType}: ${problem}`,
        });
      }
    }
    for (const [gameType, game] of Object.entries(settings.gameTypes)) {
      if (!game) continue;
      if (game.firstMover === 'RPS' && !game.rps) {
        context.addIssue({
          code: 'custom',
          path: ['gameTypes', gameType, 'rps'],
          message: 'required when firstMover is RPS',
        });
      }
      if (game.firstMover !== 'NONE' && !game.firstMoverAfterRound1) {
        context.addIssue({
          code: 'custom',
          path: ['gameTypes', gameType, 'firstMoverAfterRound1'],
          message: 'required unless firstMover is NONE',
        });
      }
      if (game.firstMoverAfterRound1 === 'RPS_EACH_ROUND' && game.firstMover !== 'RPS') {
        context.addIssue({
          code: 'custom',
          path: ['gameTypes', gameType, 'firstMoverAfterRound1'],
          message: 'RPS_EACH_ROUND needs firstMover RPS',
        });
      }
    }
  });

export class InvalidBattleSettingsError extends Error {}

/** Reads and checks the battle config file (ADR-0018). Throws at boot: a bad file must not start the API. */
export function loadBattleSettingsFile(path: string, isProduction: boolean): BattleSettings {
  let json: unknown;
  try {
    json = JSON.parse(readFileSync(path, 'utf8'));
  } catch (error) {
    throw new InvalidBattleSettingsError(`Battle config ${path} could not be read: ${(error as Error).message}`);
  }
  const result = settingsSchema.safeParse(json);
  if (!result.success) {
    const problems = result.error.issues.map((issue) => `- ${issue.path.join('.') || '(root)'}: ${issue.message}`);
    throw new InvalidBattleSettingsError([`Battle config ${path} is invalid:`, ...problems].join('\n'));
  }
  if (isProduction && result.data.devOnly) {
    throw new InvalidBattleSettingsError(
      `Battle config ${path} holds placeholder values ("devOnly": true); production needs a reviewed config (ADR-0018).`,
    );
  }
  return result.data;
}
