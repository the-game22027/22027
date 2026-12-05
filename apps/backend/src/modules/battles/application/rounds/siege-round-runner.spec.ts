import type {
  AnswerCatalogQuery,
  AnswerChecker,
  CatalogEntityView,
  EngineContent,
  LinkGraphQuery,
  PlayerFactsQuery,
  TypedAnswerRules,
} from '@modules/question-bank';
import { SeededRandom } from '../../domain/random-source';
import type { RoundAction, RoundResult } from '../../domain/games/game-rules';
import type { SiegeGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import type { RoundHost, ViewerData } from './round-runner';
import { SiegeRoundRunner } from './siege-round-runner';

const ANSWER_RULES: TypedAnswerRules = {
  maxLength: 80,
  typoTolerance: [{ fromLetters: 5, edits: 1 }],
  singleWordMaxSharedBy: 3,
};

const SETTINGS: SiegeGameSettings = {
  enabled: true,
  roundCount: 1,
  targetScore: null,
  players: { min: 2, max: 2 },
  firstMover: 'RPS',
  firstMoverAfterRound1: 'ALTERNATE',
  rps: { pickMs: 5_000, maxReplays: 2, revealMs: 1_000, botPickDelayMs: { min: 100, max: 100 } },
  turnMs: 20_000,
  maxTurns: 25,
  showWrongAnswers: true,
  revealAnswersAtEnd: true,
  revealAnswersPerCell: 2,
  points: { roundWin: 10, roundDraw: 3 },
  selection: { difficulties: null },
};

const ENTITIES: Record<string, CatalogEntityView> = {
  p_cr7: { id: 'p_cr7', kind: 'PLAYER', names: { en: 'Cristiano Ronaldo', ar: 'كريستيانو رونالدو' }, popularity: 300 },
  p_r9: { id: 'p_r9', kind: 'PLAYER', names: { en: 'Ronaldo Nazario', ar: 'رونالدو نازاريو' }, popularity: 260 },
  p_charlton: {
    id: 'p_charlton',
    kind: 'PLAYER',
    names: { en: 'Bobby Charlton', ar: 'بوبي تشارلتون' },
    popularity: 180,
  },
  p_best: { id: 'p_best', kind: 'PLAYER', names: { en: 'George Best', ar: 'جورج بيست' }, popularity: 190 },
  p_messi: { id: 'p_messi', kind: 'PLAYER', names: { en: 'Lionel Messi', ar: 'ليونيل ميسي' }, popularity: 310 },
  p_decoy: { id: 'p_decoy', kind: 'PLAYER', names: { en: 'Harry Maguire', ar: 'هاري ماغواير' }, popularity: 90 },
};

function makeContent(size = 3): EngineContent {
  return {
    contentId: 'content-siege-1',
    gameType: 'SIEGE',
    answerKind: 'PLAYER',
    difficulty: 3,
    body: {
      gameType: 'SIEGE',
      size,
      cells: Array.from({ length: size * size }, (_, index) => ({
        clubEntityId: `club-${String(index)}`,
        clubName: { en: `Club ${String(index)}`, ar: `نادي ${String(index)}` },
        kind: index === 0 ? ('LEAGUE_GOALS' as const) : ('BALLON_DOR' as const),
        title: { en: `Title ${String(index)}`, ar: `عنوان ${String(index)}` },
        threshold: index === 0 ? 100 : null,
      })),
    },
    acceptedAnswers: Array.from({ length: size * size }, (_, slot) => ({
      slot,
      entityIds: slot === 1 ? ['p_charlton', 'p_cr7', 'p_best'] : ['p_cr7', 'p_r9', 'p_messi'],
    })),
  };
}

function makeViewer(id: string, locale: 'en' | 'ar', bot: LiveParticipant['bot'] = null): LiveParticipant {
  return {
    id,
    kind: bot ? 'BOT' : 'HUMAN',
    seat: id === 'p1' ? 1 : 2,
    userId: bot ? null : `user-${id}`,
    user: bot ? null : { id: `user-${id}`, displayName: id, username: id, avatarUrl: null },
    bot,
    locale,
    ready: true,
    activeSocketId: bot ? null : `sock-${id}`,
    connected: !bot,
    forfeited: false,
  };
}

interface HarnessOptions {
  settings?: SiegeGameSettings;
  carryOver?: unknown;
  participants?: LiveParticipant[];
}

function makeHarness(options: HarnessOptions = {}) {
  let now = new Date('2026-12-05T12:00:00.000Z');
  const participants = options.participants ?? [makeViewer('p1', 'ar'), makeViewer('p2', 'en')];
  const emitted: { type: string; ar: Record<string, unknown>; en: Record<string, unknown> }[] = [];
  const timers = new Map<string, { at: Date; task: () => Promise<void> }>();
  const actions: RoundAction[] = [];
  const warnings: string[] = [];
  let ended: { result: RoundResult; ar: Record<string, unknown>; en: Record<string, unknown> } | null = null;

  const catalog = {
    findEntitiesByIds: jest.fn((ids: readonly string[]) =>
      Promise.resolve(ids.map((id) => ENTITIES[id]).filter((e): e is CatalogEntityView => e !== undefined)),
    ),
    findDecoyEntityIds: jest.fn(() => Promise.resolve(['p_decoy'])),
  } as unknown as AnswerCatalogQuery;

  const checker = {
    judgeTypedText: jest.fn((_contentId: string, _slot: number, text: string) => {
      if (text === 'كريستيانو' || text === 'Ronaldo') {
        return Promise.resolve({ verdict: 'CORRECT' as const, entityId: 'p_cr7', match: 'EXACT' as const });
      }
      if (text === 'ميسي') {
        return Promise.resolve({ verdict: 'CORRECT' as const, entityId: 'p_messi', match: 'EXACT' as const });
      }
      if (text === 'رونالدو البرازيلي') {
        return Promise.resolve({ verdict: 'CORRECT' as const, entityId: 'p_r9', match: 'EXACT' as const });
      }
      return Promise.resolve({ verdict: 'WRONG' as const, entityId: null, match: 'NONE' as const });
    }),
  } as unknown as AnswerChecker;

  const host: RoundHost = {
    gameType: 'SIEGE',
    firstMoverId: 'p1',
    carryOver: options.carryOver,
    random: new SeededRandom(42),
    checker,
    catalog,
    linkGraph: {} as LinkGraphQuery,
    playerFacts: {} as PlayerFactsQuery,
    answerRules: ANSWER_RULES,
    now: () => now,
    participants: () => participants,
    activeParticipantIds: () => participants.map((p) => p.id),
    roomHostParticipantId: () => null,
    emit: (type: string, dataFor: ViewerData) => {
      emitted.push({
        type,
        ar: dataFor(participants[0]),
        en: dataFor(participants[1] ?? makeViewer('en-viewer', 'en')),
      });
      return Promise.resolve();
    },
    emitTo: () => Promise.resolve(),
    warn: (message: string) => {
      warnings.push(message);
    },
    schedule: (key: string, at: Date, task: () => Promise<void>) => {
      timers.set(key, { at, task });
    },
    cancel: (key: string) => {
      timers.delete(key);
    },
    recordAction: (action: RoundAction) => {
      actions.push(action);
      return Promise.resolve();
    },
    endRound: (result: RoundResult, revealFor: ViewerData) => {
      ended = {
        result,
        ar: revealFor(participants[0]),
        en: revealFor(participants[1] ?? makeViewer('en-viewer', 'en')),
      };
      return Promise.resolve();
    },
  };

  const runner = new SiegeRoundRunner(1, makeContent(3), options.settings ?? SETTINGS, 500, host);
  return {
    runner,
    participants,
    emitted,
    timers,
    actions,
    warnings,
    getEnded: () => ended,
    advanceMs: (ms: number) => {
      now = new Date(now.getTime() + ms);
    },
    fireTimer: async (key: string) => {
      const entry = timers.get(key);
      if (!entry) throw new Error(`No timer ${key}`);
      timers.delete(key);
      now = entry.at;
      await entry.task();
    },
  };
}

describe('SiegeRoundRunner', () => {
  it('enforces the exact refusal order without spending the turn and schedules deadlines from Clock', async () => {
    const h = makeHarness();
    await h.runner.start();

    expect(h.emitted[0].type).toBe('round:start');
    expect(h.emitted[0].ar).toMatchObject({
      roundNo: 1,
      gameType: 'SIEGE',
      firstMoverId: 'p1',
      positions: { p1: { row: 2, col: 2 }, p2: { row: 0, col: 0 } },
    });
    expect(h.emitted[1].type).toBe('siege:turn');
    expect(h.emitted[1].ar).toMatchObject({
      roundNo: 1,
      turnNo: 1,
      participantId: 'p1',
      turnDeadlineAt: '2026-12-05T12:00:20.000Z',
    });

    // Advance past turnDeadlineAt + grace so every late-window condition would fail too.
    h.advanceMs(25_000);
    // 1. NOT_YOUR_TURN beats CELL_NOT_REACHABLE, EMPTY_ANSWER, ANSWER_WINDOW_CLOSED
    await expect(
      h.runner.handleCommand('p2', { type: 'SIEGE_MOVE', cell: { row: 9, col: 9 }, answer: { text: '' } }),
    ).resolves.toBe('NOT_YOUR_TURN');
    // 2. CELL_NOT_REACHABLE beats EMPTY_ANSWER and ANSWER_WINDOW_CLOSED
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 0, col: 0 }, answer: { text: '' } }),
    ).resolves.toBe('CELL_NOT_REACHABLE');
    // 3. EMPTY_ANSWER beats ANSWER_WINDOW_CLOSED
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 1, col: 2 }, answer: { text: '   ' } }),
    ).resolves.toBe('EMPTY_ANSWER');
    // 4. ANSWER_WINDOW_CLOSED when cell is reachable and text is non-empty
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 1, col: 2 }, answer: { text: 'كريستيانو' } }),
    ).resolves.toBe('ANSWER_WINDOW_CLOSED');

    // None of those refusals spent the turn or recorded an action.
    expect(h.actions).toHaveLength(0);
    expect(h.runner.snapshotFor(h.participants[0])).toMatchObject({ turnNo: 1, turnOf: 'p1' });
  });

  it('handles moves, carryOver used players, snapshots, timeout, and popularity-sorted burnt-cell reveals', async () => {
    const h = makeHarness({ carryOver: { usedPlayers: ['p_r9'] } });
    await h.runner.start();

    // Snapshot already carries localized usedNames from carryOver.
    expect(h.runner.snapshotFor(h.participants[0])).toMatchObject({
      phase: 'PLAYING',
      usedNames: [{ entityId: 'p_r9', name: 'رونالدو نازاريو' }],
      turnOf: 'p1',
      turnNo: 1,
    });

    // Turn 1 (p1): right move (2,2)->(1,2) with Cristiano
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 1, col: 2 }, answer: { text: 'كريستيانو' } }),
    ).resolves.toBeNull();
    expect(h.emitted.find((e) => e.type === 'siege:moved')?.ar).toMatchObject({
      from: { row: 2, col: 2 },
      to: { row: 1, col: 2 },
      answer: { entityId: 'p_cr7', name: 'كريستيانو رونالدو' },
    });

    // Turn 2 (p2): tries p_r9 (carried over from board 1!) on (0,1) -> PLAYER_ALREADY_USED + burns (0,1)
    await expect(
      h.runner.handleCommand('p2', {
        type: 'SIEGE_MOVE',
        cell: { row: 0, col: 1 },
        answer: { text: 'رونالدو البرازيلي' },
      }),
    ).resolves.toBeNull();
    expect(h.emitted.find((e) => e.type === 'siege:missed')?.en).toMatchObject({
      cell: { row: 0, col: 1 },
      reason: 'PLAYER_ALREADY_USED',
      usedName: 'Ronaldo Nazario',
    });

    // Turn 3 (p1): moves (1,2)->(1,1) with Messi
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 1, col: 1 }, answer: { text: 'ميسي' } }),
    ).resolves.toBeNull();

    // Turn 4 (p2): times out -> burns only remaining neighbour (1,0)
    await h.fireTimer('rules:turn');
    expect(h.emitted.filter((e) => e.type === 'siege:missed').at(-1)?.en).toMatchObject({
      cell: { row: 1, col: 0 },
      reason: 'TIMEOUT',
    });

    // Turn 5 (p1): moves (1,1)->(2,1) -> next turn is p2 at (0,0) with 0 reachable cells -> TRAPPED!
    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 2, col: 1 }, answer: { text: 'Wrong name' } }),
    ).resolves.toBeNull();

    const ended = h.getEnded();
    expect(ended).not.toBeNull();
    expect(ended?.result).toMatchObject({
      winnerParticipantId: 'p1',
      endReason: 'TRAPPED',
      points: { p1: 10 },
      carryOver: { usedPlayers: ['p_r9', 'p_cr7', 'p_messi'] },
    });
    // Burnt cell 1 has candidates ['p_charlton'(180), 'p_cr7'(300), 'p_best'(190)] -> top 2 by popularity: cr7, best!
    expect(ended?.en).toMatchObject({
      outcome: 'TRAPPED',
      trappedId: 'p2',
      answers: {
        '1': ['Cristiano Ronaldo', 'George Best'],
      },
    });
  });

  it('respects alternate config (revealAnswersAtEnd: false, small maxTurns) and logs a warning on MAX_TURNS', async () => {
    const h = makeHarness({
      settings: {
        ...SETTINGS,
        turnMs: 5_000,
        maxTurns: 1,
        revealAnswersAtEnd: false,
        showWrongAnswers: false,
      },
    });
    await h.runner.start();
    expect(h.emitted[1].en.turnDeadlineAt).toBe('2026-12-05T12:00:05.000Z');

    await expect(
      h.runner.handleCommand('p1', { type: 'SIEGE_MOVE', cell: { row: 1, col: 2 }, answer: { text: 'Nope' } }),
    ).resolves.toBeNull();

    expect(h.emitted.find((e) => e.type === 'siege:missed')?.en).not.toHaveProperty('text');
    expect(h.warnings).toHaveLength(1);
    expect(h.warnings[0]).toContain('maxTurns');
    expect(h.getEnded()?.result.endReason).toBe('MAX_TURNS');
    expect(h.getEnded()?.en).not.toHaveProperty('answers');
  });

  it('drives a bot turn to choose a legal reachable cell and answer right when it knows the slot', async () => {
    const botParticipant = makeViewer('p1', 'en', {
      profileKey: 'test',
      profile: {
        displayNames: { en: 'Bot', ar: 'بوت' },
        knowsAnswerByDifficulty: [1, 1, 1, 1, 1],
        guessChance: 1,
        buzzAtShareOfSteps: { min: 0, max: 0 },
        reactionDelayMs: { min: 10, max: 10 },
        typingDelayMs: { min: 100, max: 100 },
      },
    });
    const h = makeHarness({ participants: [botParticipant, makeViewer('p2', 'en')] });
    await h.runner.start();
    expect(h.timers.has('bot-turn:p1')).toBe(true);

    await h.fireTimer('bot-turn:p1');
    const moved = h.emitted.find((e) => e.type === 'siege:moved')?.en;
    expect(moved).toBeDefined();
    expect(moved?.participantId).toBe('p1');
    // From (2,2), only (1,2) and (2,1) are legal reachable cells.
    expect([
      { row: 1, col: 2 },
      { row: 2, col: 1 },
    ]).toContainEqual(moved?.to);
  });
});
