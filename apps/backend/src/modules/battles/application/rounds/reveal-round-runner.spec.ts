import type {
  AnswerCatalogQuery,
  AnswerChecker,
  CatalogEntityView,
  EngineContent,
  LinkGraphQuery,
  PlayerFactsQuery,
  TypedAnswerRules,
} from '@modules/question-bank';
import type { RoundAction, RoundResult } from '../../domain/games/game-rules';
import { SeededRandom } from '../../domain/random-source';
import type { RevealGameSettings } from '../battle-settings';
import type { LiveParticipant } from '../live-participant';
import { RevealRoundRunner } from './reveal-round-runner';
import type { RoundHost, ViewerData } from './round-runner';

const ANSWER_RULES: TypedAnswerRules = {
  maxLength: 60,
  typoTolerance: [{ fromLetters: 4, edits: 1 }],
  singleWordMaxSharedBy: 15,
};

const BASE_SETTINGS: RevealGameSettings = {
  enabled: true,
  roundCount: 3,
  firstMover: 'NONE',
  revealIntervalMs: 1_800,
  resumeDelayMs: 1_500,
  answerWindowMs: 8_000,
  finalWindowMs: 5_000,
  attemptsPerPlayer: 1,
  showWrongAnswers: true,
  points: { correct: 10, perUnrevealedStep: 2, wrong: 0 },
  selection: { difficulties: null },
};

const ENTITIES: Record<string, CatalogEntityView> = {
  e_messi: { id: 'e_messi', kind: 'PLAYER', names: { en: 'Lionel Messi', ar: 'ليونيل ميسي' }, popularity: 310 },
  e_real: {
    id: 'e_real',
    kind: 'CLUB',
    names: { en: 'Real Madrid', ar: 'ريال مدريد' },
    popularity: 400,
    logoUrl: 'https://example.com/real.svg',
  },
  e_nani: { id: 'e_nani', kind: 'PLAYER', names: { en: 'Nani', ar: 'ناني' }, popularity: 140 },
};

function makeParticipant(id: string, locale: 'ar' | 'en', seat: number): LiveParticipant {
  return {
    id,
    kind: 'HUMAN',
    userId: `user-${id}`,
    locale,
    seat,
    user: { id: `user-${id}`, displayName: id, username: id, avatarUrl: null },
    bot: null,
    ready: true,
    activeSocketId: `sock-${id}`,
    connected: true,
    forfeited: false,
  };
}

function makeContent(answerEntityId = 'e_messi', answerKind: 'PLAYER' | 'CLUB' = 'PLAYER'): EngineContent {
  return {
    contentId: 'content-buzzer-1',
    gameType: 'BUZZER',
    answerKind,
    difficulty: 2,
    body: {
      gameType: 'BUZZER',
      answerKind,
      steps: { ar: ['سجل هاتريك', 'في النهائي'], en: ['Scored a hat-trick', 'in the final'] },
      explanation: null,
      answerNumber: null,
    },
    acceptedAnswers: [{ slot: 0, entityIds: [answerEntityId] }],
  };
}

function makeHarness(settings: RevealGameSettings = BASE_SETTINGS, content: EngineContent = makeContent()) {
  const participants = [makeParticipant('p1', 'ar', 0), makeParticipant('p2', 'en', 1)];
  const emitted: { type: string; ar: Record<string, unknown>; en: Record<string, unknown> }[] = [];
  let ended: { result: RoundResult; ar: Record<string, unknown>; en: Record<string, unknown> } | null = null;
  const now = new Date('2026-12-05T18:00:00.000Z');

  const catalog = {
    findEntitiesByIds: jest.fn((ids: readonly string[]) =>
      Promise.resolve(ids.map((id) => ENTITIES[id]).filter((e): e is CatalogEntityView => e !== undefined)),
    ),
    findDecoyEntityIds: jest.fn(() => Promise.resolve(['e_nani'])),
  } as unknown as AnswerCatalogQuery;

  const checker = {
    judgeTypedText: jest.fn((_contentId: string, _slot: number, text: string) => {
      const clean = text.trim();
      if (clean === 'ميسي') {
        return Promise.resolve({ verdict: 'CORRECT' as const, entityId: 'e_messi', match: 'EXACT' as const });
      }
      if (clean === 'Nani') {
        return Promise.resolve({ verdict: 'WRONG' as const, entityId: 'e_nani', match: 'OTHER_ENTITY' as const });
      }
      return Promise.resolve({ verdict: 'WRONG' as const, entityId: null, match: 'NONE' as const });
    }),
  } as unknown as AnswerChecker;

  const host: RoundHost = {
    gameType: 'BUZZER',
    firstMoverId: null,
    carryOver: undefined,
    random: new SeededRandom(1),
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
      emitted.push({ type, ar: dataFor(participants[0]), en: dataFor(participants[1]) });
      return Promise.resolve();
    },
    emitTo: () => Promise.resolve(),
    warn: () => undefined,
    schedule: () => undefined,
    cancel: () => undefined,
    recordAction: (_action: RoundAction) => Promise.resolve(),
    endRound: (result: RoundResult, revealFor: ViewerData) => {
      ended = { result, ar: revealFor(participants[0]), en: revealFor(participants[1]) };
      return Promise.resolve();
    },
  };

  const runner = new RevealRoundRunner(1, content, settings, 300, host);
  return { runner, emitted, getEnded: () => ended };
}

describe('RevealRoundRunner answer visibility', () => {
  it('broadcasts unmatched typed wrong guesses as { text } and localized entities as EntityRef', async () => {
    const { runner, emitted, getEnded } = makeHarness();
    await runner.start();

    expect(await runner.handleCommand('p1', { type: 'BUZZ' })).toBeNull();
    expect(await runner.handleCommand('p1', { type: 'ANSWER', answer: { text: '  ابو تريكة  ' } })).toBeNull();

    const firstWrong = emitted.find((e) => e.type === 'round:wrong');
    expect(firstWrong?.ar).toMatchObject({ participantId: 'p1', answer: { text: 'ابو تريكة' }, timedOut: false });
    expect(firstWrong?.en).toMatchObject({ participantId: 'p1', answer: { text: 'ابو تريكة' }, timedOut: false });

    expect(await runner.handleCommand('p2', { type: 'BUZZ' })).toBeNull();
    expect(await runner.handleCommand('p2', { type: 'ANSWER', answer: { text: 'Nani' } })).toBeNull();

    const wrongs = emitted.filter((e) => e.type === 'round:wrong');
    expect(wrongs[1]?.ar).toMatchObject({ participantId: 'p2', answer: { entityId: 'e_nani', name: 'ناني' } });
    expect(wrongs[1]?.en).toMatchObject({ participantId: 'p2', answer: { entityId: 'e_nani', name: 'Nani' } });

    expect(getEnded()?.ar['playerAnswers']).toEqual({
      p1: { text: 'ابو تريكة' },
      p2: { entityId: 'e_nani', name: 'ناني' },
    });
  });

  it('includes the winner answer in round:result and hides wrong answers when showWrongAnswers is false', async () => {
    const { runner, emitted, getEnded } = makeHarness({ ...BASE_SETTINGS, showWrongAnswers: false });
    await runner.start();

    expect(await runner.handleCommand('p1', { type: 'BUZZ' })).toBeNull();
    expect(await runner.handleCommand('p1', { type: 'ANSWER', answer: { text: 'كرستيانو' } })).toBeNull();

    const wrong = emitted.find((e) => e.type === 'round:wrong');
    expect(wrong?.ar['answer']).toBeUndefined();

    expect(await runner.handleCommand('p2', { type: 'BUZZ' })).toBeNull();
    expect(await runner.handleCommand('p2', { type: 'ANSWER', answer: { text: 'ميسي' } })).toBeNull();

    expect(getEnded()?.ar['playerAnswers']).toEqual({
      p2: { entityId: 'e_messi', name: 'ليونيل ميسي' },
    });
  });

  it('sends the logo with a club answer in round:result, and none with a player answer', async () => {
    const club = makeHarness(BASE_SETTINGS, makeContent('e_real', 'CLUB'));
    await club.runner.start();
    await club.runner.handleCommand('p1', { type: 'BUZZ' });
    await club.runner.handleCommand('p1', { type: 'ANSWER', answer: { text: 'ميسي' } });
    expect(club.getEnded()?.ar['answer']).toEqual({
      entityId: 'e_real',
      name: 'ريال مدريد',
      logoUrl: 'https://example.com/real.svg',
    });

    const player = makeHarness();
    await player.runner.start();
    await player.runner.handleCommand('p1', { type: 'BUZZ' });
    await player.runner.handleCommand('p1', { type: 'ANSWER', answer: { text: 'ميسي' } });
    expect(player.getEnded()?.ar['answer']).toEqual({ entityId: 'e_messi', name: 'ليونيل ميسي' });
  });
});
