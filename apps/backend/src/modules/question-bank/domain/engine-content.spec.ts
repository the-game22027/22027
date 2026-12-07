import { listEntityReferencesOfBody, toEngineBody } from './engine-content';
import type { GameBody } from './question-content';

const ids = new Map([
  ['wd:ronaldo', 'id-ronaldo'],
  ['wd:sporting', 'id-sporting'],
  ['wd:united', 'id-united'],
  ['wd:spain', 'id-spain'],
]);
const idOf = (ref: string) => ids.get(ref);

const career: GameBody = {
  gameType: 'CAREER',
  player: 'wd:ronaldo',
  spells: [
    { club: 'wd:sporting', fromYear: 2002, toYear: 2003, loan: false },
    { club: 'wd:united', fromYear: 2003, toYear: null, loan: true },
  ],
};

const buzzer: GameBody = {
  gameType: 'BUZZER',
  answerKind: 'NATIONAL_TEAM',
  steps: { en: ['Which country', 'won 2010?'], ar: ['أي منتخب', 'فاز 2010؟'] },
  explanation: { en: 'Spain beat the Netherlands.' },
  answerNumber: null,
};

describe('the engine view of stored content', () => {
  it('turns every catalog reference of a career into an entity id', () => {
    expect(toEngineBody(career, idOf, ['ar', 'en'])).toEqual({
      gameType: 'CAREER',
      playerEntityId: 'id-ronaldo',
      spells: [
        { clubEntityId: 'id-sporting', fromYear: 2002, toYear: 2003, loan: false },
        { clubEntityId: 'id-united', fromYear: 2003, toYear: null, loan: true },
      ],
    });
  });

  it("keeps only the battle's locales, and an explanation only where it exists", () => {
    const body = toEngineBody(buzzer, idOf, ['ar']);
    expect(body).toMatchObject({ steps: { ar: ['أي منتخب', 'فاز 2010؟'] }, explanation: {} });
    expect(toEngineBody(buzzer, idOf, ['en'])).toMatchObject({ explanation: { en: 'Spain beat the Netherlands.' } });
  });

  it('turns the lineup players, shown names and fake into entity ids', () => {
    const lineup: GameBody = {
      gameType: 'LINEUP',
      title: { en: 'Portugal against Spain', ar: 'البرتغال أمام إسبانيا' },
      slots: [{ line: 'FWD', role: 'LW', shirtNumber: 7, captain: true, player: 'wd:ronaldo' }],
      shown: ['wd:sporting', 'wd:ronaldo'],
      fake: 'wd:sporting',
    };
    expect(toEngineBody(lineup, idOf, ['ar'])).toEqual({
      gameType: 'LINEUP',
      title: { ar: 'البرتغال أمام إسبانيا' },
      matchLine: null,
      team: null,
      opponent: null,
      slots: [{ line: 'FWD', role: 'LW', shirtNumber: 7, captain: true, playerEntityId: 'id-ronaldo' }],
      shownEntityIds: ['id-sporting', 'id-ronaldo'],
      fakeEntityId: 'id-sporting',
    });
    expect(listEntityReferencesOfBody(lineup)).toEqual(['wd:ronaldo', 'wd:sporting']);
  });

  it("keeps the lineup teams and match line in the battle's languages, logos as they are", () => {
    const lineup: GameBody = {
      gameType: 'LINEUP',
      title: { en: 'Portugal against Spain', ar: 'البرتغال أمام إسبانيا' },
      matchLine: { en: 'final (1–0)', ar: 'النهائي (1–0)' },
      team: { names: { en: 'Portugal', ar: 'البرتغال' }, logoUrl: 'https://upload.wikimedia.org/pt.png' },
      opponent: { names: { en: 'Spain', ar: 'إسبانيا' }, logoUrl: null },
      slots: [],
      shown: [],
      fake: 'wd:sporting',
    };
    expect(toEngineBody(lineup, idOf, ['ar'])).toMatchObject({
      matchLine: { ar: 'النهائي (1–0)' },
      team: { names: { ar: 'البرتغال' }, logoUrl: 'https://upload.wikimedia.org/pt.png' },
      opponent: { names: { ar: 'إسبانيا' }, logoUrl: null },
    });
  });

  it('turns a ONE_TWO seed into its entity id', () => {
    const seed: GameBody = { gameType: 'ONE_TWO', seed: 'wd:ronaldo' };
    expect(toEngineBody(seed, idOf, ['en'])).toEqual({ gameType: 'ONE_TWO', seedEntityId: 'id-ronaldo' });
    expect(listEntityReferencesOfBody(seed)).toEqual(['wd:ronaldo']);
  });

  it('turns a BRIDGE board into entity ids, row by row', () => {
    const board: GameBody = { gameType: 'BRIDGE', size: 3, clubs: ['wd:sporting', 'wd:united'] };
    expect(toEngineBody(board, idOf, ['en'])).toEqual({
      gameType: 'BRIDGE',
      size: 3,
      clubEntityIds: ['id-sporting', 'id-united'],
    });
    expect(listEntityReferencesOfBody(board)).toEqual(['wd:sporting', 'wd:united']);
  });

  it('turns the IMPOSTER secret into an entity id', () => {
    const imposter: GameBody = { gameType: 'IMPOSTER', secret: 'wd:ronaldo' };
    expect(toEngineBody(imposter, idOf, ['en'])).toEqual({ gameType: 'IMPOSTER', secretEntityId: 'id-ronaldo' });
    expect(listEntityReferencesOfBody(imposter)).toEqual(['wd:ronaldo']);
  });

  it("keeps the viewers' locales of every THREAD room and its jump question", () => {
    const thread: GameBody = {
      gameType: 'THREAD',
      rooms: [
        {
          hop: 'FINAL_WINNER',
          answerKind: 'CLUB',
          text: { en: 'Who won?', ar: 'من فاز؟' },
          jumpText: { en: 'J', ar: 'ق' },
        },
        { hop: 'CAPTAIN', answerKind: 'PLAYER', text: { en: 'Captain?', ar: 'القائد؟' }, jumpText: null },
      ],
    };
    expect(toEngineBody(thread, idOf, ['ar'])).toEqual({
      gameType: 'THREAD',
      rooms: [
        { hop: 'FINAL_WINNER', answerKind: 'CLUB', text: { ar: 'من فاز؟' }, jumpText: { ar: 'ق' } },
        { hop: 'CAPTAIN', answerKind: 'PLAYER', text: { ar: 'القائد؟' }, jumpText: null },
      ],
    });
    expect(listEntityReferencesOfBody(thread)).toEqual([]);
  });

  it('fails loudly when content lacks a locale or points outside the catalog', () => {
    const englishOnly: GameBody = { ...buzzer, steps: { en: ['a', 'b'] } };
    expect(() => toEngineBody(englishOnly, idOf, ['ar'])).toThrow('no text in locale ar');
    const unknownPlayer: GameBody = { ...career, player: 'wd:nobody' };
    expect(() => toEngineBody(unknownPlayer, idOf, ['en'])).toThrow('wd:nobody');
  });

  it('turns grid criteria into entity ids and keeps their kinds', () => {
    const grid: GameBody = {
      gameType: 'GRID',
      rows: [{ kind: 'CLUB', entity: 'wd:united' }],
      cols: [{ kind: 'NATIONALITY', entity: 'wd:spain' }],
    };
    expect(toEngineBody(grid, idOf, ['en'])).toEqual({
      gameType: 'GRID',
      rows: [{ kind: 'CLUB', entityId: 'id-united' }],
      cols: [{ kind: 'NATIONALITY', entityId: 'id-spain' }],
    });
  });

  it('turns a mines category into entity ids and keeps a decade as a year', () => {
    const byNationality: GameBody = {
      gameType: 'MINES',
      criteria: [
        { kind: 'CLUB', entity: 'wd:united' },
        { kind: 'NATIONALITY', entity: 'wd:spain' },
      ],
    };
    const byDecade: GameBody = {
      gameType: 'MINES',
      criteria: [
        { kind: 'CLUB', entity: 'wd:united' },
        { kind: 'DECADE', fromYear: 2000 },
      ],
    };
    expect(toEngineBody(byNationality, idOf, ['en'])).toEqual({
      gameType: 'MINES',
      criteria: [
        { kind: 'CLUB', entityId: 'id-united' },
        { kind: 'NATIONALITY', entityId: 'id-spain' },
      ],
    });
    expect(toEngineBody(byDecade, idOf, ['en'])).toMatchObject({ criteria: [{}, { kind: 'DECADE', fromYear: 2000 }] });
    expect(listEntityReferencesOfBody(byDecade)).toEqual(['wd:united']);
  });

  it('keeps auction titles only in the battle locales and references no entity', () => {
    const auction: GameBody = {
      gameType: 'AUCTION',
      lists: [{ kind: 'SCORERS', title: { en: 'Liverpool scorers', ar: 'هدافو ليفربول' } }],
    };
    expect(toEngineBody(auction, idOf, ['ar'])).toEqual({
      gameType: 'AUCTION',
      lists: [{ kind: 'SCORERS', title: { ar: 'هدافو ليفربول' } }],
    });
    expect(listEntityReferencesOfBody(auction)).toEqual([]);
  });

  it('keeps vault questions with their answers for the engine, in the battle locales only', () => {
    const vault: GameBody = {
      gameType: 'VAULT',
      questions: [{ template: 'SHIRT_NUMBER', text: { en: 'Which number?', ar: 'أي رقم؟' }, answerNumber: 11 }],
    };
    expect(toEngineBody(vault, idOf, ['en'])).toEqual({
      gameType: 'VAULT',
      questions: [{ template: 'SHIRT_NUMBER', text: { en: 'Which number?' }, answerNumber: 11 }],
    });
    expect(listEntityReferencesOfBody(vault)).toEqual([]);
  });

  it('lists the references a body points at, so they load in one query', () => {
    expect(listEntityReferencesOfBody(career)).toEqual(['wd:ronaldo', 'wd:sporting', 'wd:united']);
    expect(listEntityReferencesOfBody(buzzer)).toEqual([]);
  });

  it('turns SIEGE cell clubs into entity ids and keeps only the battle locales', () => {
    const siege: GameBody = {
      gameType: 'SIEGE',
      size: 3,
      cells: [
        {
          club: { id: 'wd:sporting', name: { en: 'Sporting CP', ar: 'سبورتنج' } },
          kind: 'UCL_WINNER',
          title: { en: 'Played for Sporting CP and won the UCL', ar: 'لعب في سبورتنج وفاز بدوري الأبطال' },
          threshold: null,
        },
        {
          club: { id: 'wd:united', name: { en: 'Man Utd', ar: 'مان يونايتد' } },
          kind: 'LEAGUE_GOALS',
          title: { en: 'Scored 100+ league goals for Man Utd', ar: 'سجل 100+ هدف في الدوري مع مان يونايتد' },
          threshold: 100,
        },
      ],
    };
    expect(toEngineBody(siege, idOf, ['ar'])).toEqual({
      gameType: 'SIEGE',
      size: 3,
      cells: [
        {
          clubEntityId: 'id-sporting',
          clubName: { ar: 'سبورتنج' },
          kind: 'UCL_WINNER',
          title: { ar: 'لعب في سبورتنج وفاز بدوري الأبطال' },
          threshold: null,
        },
        {
          clubEntityId: 'id-united',
          clubName: { ar: 'مان يونايتد' },
          kind: 'LEAGUE_GOALS',
          title: { ar: 'سجل 100+ هدف في الدوري مع مان يونايتد' },
          threshold: 100,
        },
      ],
    });
    expect(listEntityReferencesOfBody(siege)).toEqual(['wd:sporting', 'wd:united']);
  });
});
