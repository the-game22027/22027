import type { KnownEntity } from './answer-catalog';
import {
  type AnswerSlot,
  type AuctionList,
  type BundleQuestion,
  computeContentHash,
  type GameContent,
  localesOfQuestion,
} from './question-content';
import { findCatalogReferenceProblems, findQuestionProblems } from './question-rules';

type GameQuestion = BundleQuestion & { content: GameContent };
const CATEGORIES = new Set(['players']);

const question = (content: Omit<GameContent, 'type' | 'category' | 'difficulty' | 'validUntil'>): GameQuestion => ({
  externalKey: 'test',
  content: { type: 'GAME', category: 'players', difficulty: 2, validUntil: null, ...content },
  provenance: { facts: [], sources: ['test'], licenses: [], kbVersion: 'none' },
  reviewedLocales: [],
  topics: [],
});

const buzzer = () =>
  question({
    body: {
      gameType: 'BUZZER',
      answerKind: 'NATIONAL_TEAM',
      steps: { en: ['Which country', 'won in 2010?'], ar: ['أي منتخب', 'فاز في 2010؟'] },
      explanation: null,
      answerNumber: null,
    },
    answers: [{ slot: 0, entities: ['wd:spain'] }],
  });

const career = () =>
  question({
    body: {
      gameType: 'CAREER',
      player: 'wd:ronaldo',
      spells: [
        { club: 'wd:sporting', fromYear: 2002, toYear: 2003, loan: false },
        { club: 'wd:united', fromYear: 2003, toYear: 2009, loan: false },
      ],
    },
    answers: [{ slot: 0, entities: ['wd:ronaldo'] }],
  });

const grid = () =>
  question({
    body: {
      gameType: 'GRID',
      rows: ['wd:real', 'wd:barca', 'wd:juve'].map((entity) => ({ kind: 'CLUB' as const, entity })),
      cols: ['wd:brazil', 'wd:france', 'wd:argentina'].map((entity) => ({ kind: 'NATIONALITY' as const, entity })),
    },
    answers: Array.from({ length: 9 }, (_, slot) => ({ slot, entities: [`wd:player${slot}`] })),
  });

const problemsOf = (q: GameQuestion) => findQuestionProblems(q, CATEGORIES).join('\n');

describe('game content shape', () => {
  it('accepts a mines category of a club plus a citizenship or a decade, with one slot of players', () => {
    const mines = (second: object, entities = ['wd:ronaldo', 'wd:nani']) =>
      question({
        body: { gameType: 'MINES', criteria: [{ kind: 'CLUB', entity: 'wd:united' }, second] } as GameContent['body'],
        answers: [{ slot: 0, entities }],
      });
    expect(problemsOf(mines({ kind: 'NATIONALITY', entity: 'wd:portugal' }))).toBe('');
    expect(problemsOf(mines({ kind: 'DECADE', fromYear: 2000 }))).toBe('');
    expect(problemsOf(mines({ kind: 'DECADE', fromYear: 2005 }))).toContain(
      'a DECADE criterion starts at a year ending in 0',
    );
    expect(problemsOf(mines({ kind: 'CLUB', entity: 'wd:city' }))).toContain('a mines category is a CLUB criterion');
    expect(problemsOf(mines({ kind: 'DECADE', fromYear: 2000 }, []))).toContain('exactly one slot 0');
    expect(localesOfQuestion(mines({ kind: 'DECADE', fromYear: 2000 }).content)).toEqual(['ar', 'en']);
  });

  it('accepts an auction round of 3 titled lists with one slot of names each', () => {
    const list = (name: string): AuctionList => ({
      kind: 'SCORERS',
      title: { en: `${name} scorers`, ar: `هدافو ${name}` },
    });
    const auction = (lists: AuctionList[] = [list('a'), list('b'), list('c')], slots = 3) =>
      question({
        body: { gameType: 'AUCTION', lists },
        answers: Array.from({ length: slots }, (_, slot) => ({ slot, entities: ['wd:ronaldo'] })),
      });
    expect(problemsOf(auction())).toBe('');
    expect(problemsOf(auction([list('a'), list('b')]))).toContain('an auction round offers 3 lists');
    expect(problemsOf(auction(undefined, 2))).toContain('auction list 3 has no names');
    expect(problemsOf(auction([list('a'), list('b'), { kind: 'SCORERS', title: { en: 'only english' } }]))).toContain(
      'list 3 must have a title in exactly the locales of list 1',
    );
    expect(localesOfQuestion(auction().content)).toEqual(['ar', 'en']);
  });

  it('accepts a hex board of size² cells with a letter pair and the same number of questions each', () => {
    const cell = (letter = { en: 'm', ar: 'م' }, questions = 2) => ({
      letter,
      questions: Array.from({ length: questions }, (_, index) => ({
        kind: 'SCORERS',
        title: { en: `list ${String(index)}`, ar: `قائمة ${String(index)}` },
      })),
    });
    const hex = (cells = Array.from({ length: 9 }, () => cell()), size = 3, slots = 18) =>
      question({
        body: { gameType: 'HEX', size, cells },
        answers: Array.from({ length: slots }, (_, slot) => ({ slot, entities: ['wd:ronaldo'] })),
      });
    expect(problemsOf(hex())).toBe('');
    expect(problemsOf(hex(undefined, 2))).toContain('a hex board is 3 to 7 cells wide');
    expect(
      problemsOf(
        hex(
          Array.from({ length: 8 }, () => cell()),
          3,
          16,
        ),
      ),
    ).toContain('a hex board of size 3 has 9 cells');
    expect(problemsOf(hex([...Array.from({ length: 8 }, () => cell()), cell(undefined, 1)], 3, 17))).toContain(
      'hex cell 9 must have 2 questions, like cell 1',
    );
    expect(problemsOf(hex([...Array.from({ length: 8 }, () => cell()), cell({ en: 'mo', ar: 'م' })]))).toContain(
      'hex cell 9 en letter must be one character',
    );
    expect(problemsOf(hex(undefined, 3, 17))).toContain('hex slot 17 has no names');
    expect(localesOfQuestion(hex().content)).toEqual(['ar', 'en']);
  });

  it('accepts a lineup of 11 starters, shown names with the fake among them, and the XI and fake slots', () => {
    const starters = Array.from({ length: 11 }, (_, index) => `wd:starter${index}`);
    const lineup = (change: Partial<{ slots: number; captains: number; shown: string[]; fake: string }> = {}) => {
      const fake = change.fake ?? 'wd:bench';
      const players = starters.slice(0, change.slots ?? 11);
      return question({
        body: {
          gameType: 'LINEUP',
          title: { en: 'Liverpool against Tottenham', ar: 'ليفربول أمام توتنهام' },
          slots: players.map((player, index) => ({
            line: index === 0 ? ('GK' as const) : ('DEF' as const),
            role: null,
            shirtNumber: index + 1,
            captain: index < (change.captains ?? 1),
            player,
          })),
          shown: change.shown ?? ['wd:starter1', fake, 'wd:starter2'],
          fake,
        },
        answers: [
          { slot: 0, entities: players },
          { slot: 1, entities: [fake] },
        ],
      });
    };
    expect(problemsOf(lineup())).toBe('');
    expect(problemsOf(lineup({ slots: 10 }))).toContain('a lineup has 11 slots');
    expect(problemsOf(lineup({ captains: 2 }))).toContain('at most one captain');
    expect(problemsOf(lineup({ fake: 'wd:starter3' }))).toContain('the fake must not be a starter');
    expect(problemsOf(lineup({ shown: ['wd:starter1', 'wd:starter2'] }))).toContain(
      'the fake must be one of the shown',
    );
    expect(problemsOf(lineup({ shown: ['wd:bench', 'wd:nobody'] }))).toContain('shown name wd:nobody is not a starter');
    expect(localesOfQuestion(lineup().content)).toEqual(['ar', 'en']);
  });

  it('accepts a vault of numeric questions (including two-digit answers) with no answer slots', () => {
    const slot = (answerNumber: number, text: Record<string, string> = { en: 'How many?', ar: 'كم؟' }) => ({
      template: 'TEAM_GOALS',
      text,
      answerNumber,
    });
    const vault = (questions = [slot(11), slot(6), slot(23), slot(0)], answers: AnswerSlot[] = []) =>
      question({ body: { gameType: 'VAULT', questions }, answers });
    expect(problemsOf(vault())).toBe('');
    expect(problemsOf(vault([slot(7)]))).toContain('a vault has 2 to 9 questions');
    expect(problemsOf(vault([slot(7), slot(-1)]))).toContain(
      'vault question 2 answer must be an integer from 0 to 9999',
    );
    expect(problemsOf(vault([slot(7), slot(10000)]))).toContain(
      'vault question 2 answer must be an integer from 0 to 9999',
    );
    expect(problemsOf(vault([slot(7), slot(1, { en: 'only english' })]))).toContain(
      'vault question 2 must have text in exactly the locales of question 1',
    );
    expect(problemsOf(vault(undefined, [{ slot: 0, entities: ['wd:ronaldo'] }]))).toContain(
      'a vault has no answer slots',
    );
    expect(localesOfQuestion(vault().content)).toEqual(['ar', 'en']);
  });

  it('accepts a bridge board of size² different clubs with no answer slots', () => {
    const clubs = Array.from({ length: 16 }, (_, index) => `wd:club${index}`);
    const bridge = (size: number, boardClubs: string[], answers: AnswerSlot[] = []) =>
      question({ body: { gameType: 'BRIDGE', size, clubs: boardClubs }, answers });
    expect(findQuestionProblems(bridge(4, clubs), CATEGORIES)).toEqual([]);
    expect(localesOfQuestion(bridge(4, clubs).content)).toEqual(['ar', 'en']);
    expect(problemsOf(bridge(2, clubs.slice(0, 4)))).toContain('a bridge board is 3 to 5 clubs wide');
    expect(problemsOf(bridge(4, clubs.slice(0, 9)))).toContain('a bridge board of size 4 has 16 clubs');
    expect(problemsOf(bridge(3, [...clubs.slice(0, 8), 'wd:club0']))).toContain('club wd:club0 appears twice');
    expect(problemsOf(bridge(3, clubs.slice(0, 9), [{ slot: 0, entities: ['wd:ronaldo'] }]))).toContain(
      'a bridge board has no answer slots',
    );
  });

  it('accepts an IMPOSTER secret that is its own one accepted answer, in every locale', () => {
    const imposter = (answers: AnswerSlot[]) =>
      question({ body: { gameType: 'IMPOSTER', secret: 'wd:ronaldo' }, answers });
    expect(findQuestionProblems(imposter([{ slot: 0, entities: ['wd:ronaldo'] }]), CATEGORIES)).toEqual([]);
    expect(localesOfQuestion(imposter([{ slot: 0, entities: ['wd:ronaldo'] }]).content)).toEqual(['ar', 'en']);
    expect(problemsOf(imposter([{ slot: 0, entities: ['wd:sporting'] }]))).toContain(
      'the player must be one of the accepted answers',
    );
  });

  it('accepts a thread of rooms with one different answer each, and a jump question in every room but the last', () => {
    const room = (index: number, answerKind: 'CLUB' | 'PLAYER' | 'COUNTRY', last = false) => ({
      hop: index === 0 ? 'FINAL_WINNER' : 'CAPTAIN',
      answerKind,
      text: { en: `Room ${String(index + 1)}?`, ar: `غرفة ${String(index + 1)}؟` },
      jumpText: last ? null : { en: `Jump ${String(index + 1)}?`, ar: `قفزة ${String(index + 1)}؟` },
    });
    const thread = (answers: AnswerSlot[], rooms = [room(0, 'CLUB'), room(1, 'PLAYER'), room(2, 'COUNTRY', true)]) =>
      question({ body: { gameType: 'THREAD', rooms }, answers });
    const three = ['wd:real', 'wd:ramos', 'wd:spain'].map((entity, slot) => ({ slot, entities: [entity] }));
    expect(findQuestionProblems(thread(three), CATEGORIES)).toEqual([]);
    expect(localesOfQuestion(thread(three).content)).toEqual(['ar', 'en']);
    expect(problemsOf(thread(three.slice(0, 2)))).toContain('thread room 3 needs exactly one answer');
    expect(problemsOf(thread([...three.slice(0, 2), { slot: 2, entities: ['wd:real'] }]))).toContain(
      'wd:real answers two thread rooms',
    );
    expect(problemsOf(thread(three, [room(0, 'CLUB'), room(1, 'PLAYER'), room(2, 'COUNTRY')]))).toContain(
      'the last thread room has no jump question',
    );
    expect(problemsOf(thread(three.slice(0, 2), [room(0, 'CLUB'), room(1, 'PLAYER', true)]))).toContain(
      'a thread has 3 to 7 rooms',
    );
  });

  it('accepts a siege board of size² club-condition cells with one answer slot each', () => {
    const cell = (
      index: number,
      kind: 'UCL_WINNER' | 'BALLON_DOR' | 'WORLD_CUP_WINNER' | 'LEAGUE_GOALS' = 'UCL_WINNER',
      threshold: number | null = kind === 'LEAGUE_GOALS' ? 100 : null,
      title: Record<string, string> = { en: `Cell ${String(index)}`, ar: `خانة ${String(index)}` },
    ) => ({
      club: { id: `wd:club${String(index)}`, name: { en: `Club ${String(index)}`, ar: `نادي ${String(index)}` } },
      kind,
      title,
      threshold,
    });
    const siege = (
      size = 3,
      cells = Array.from({ length: size * size }, (_, index) =>
        cell(index, index === 0 ? 'LEAGUE_GOALS' : 'UCL_WINNER'),
      ),
      slots = size * size,
    ) =>
      question({
        body: { gameType: 'SIEGE', size, cells },
        answers: Array.from({ length: slots }, (_, slot) => ({ slot, entities: ['wd:ronaldo'] })),
      });
    expect(problemsOf(siege())).toBe('');
    expect(localesOfQuestion(siege().content)).toEqual(['ar', 'en']);
    expect(problemsOf(siege(2))).toContain('a siege board is 3 to 7 cells wide');
    expect(
      problemsOf(
        siege(
          3,
          Array.from({ length: 8 }, (_, index) => cell(index)),
          8,
        ),
      ),
    ).toContain('a siege board of size 3 has 9 cells');
    expect(problemsOf(siege(3, undefined, 8))).toContain('siege cell 8 has no valid player');
    expect(
      problemsOf(
        siege(3, [cell(0, 'LEAGUE_GOALS', null), ...Array.from({ length: 8 }, (_, index) => cell(index + 1))]),
      ),
    ).toContain('LEAGUE_GOALS needs a positive integer threshold');
    expect(
      problemsOf(siege(3, [cell(0, 'UCL_WINNER', 100), ...Array.from({ length: 8 }, (_, index) => cell(index + 1))])),
    ).toContain('threshold is only for LEAGUE_GOALS');
    expect(
      problemsOf(
        siege(3, [
          cell(0, 'UCL_WINNER', null),
          cell(0, 'UCL_WINNER', null),
          ...Array.from({ length: 7 }, (_, index) => cell(index + 2)),
        ]),
      ),
    ).toContain('siege cell wd:club0:UCL_WINNER appears twice on the board');
  });

  it('accepts a valid buzzer, career and grid', () => {
    expect([buzzer(), career(), grid()].map((q) => findQuestionProblems(q, CATEGORIES))).toEqual([[], [], []]);
  });

  it('requires the same number of reveal steps in every locale', () => {
    const q = buzzer();
    if (q.content.body.gameType === 'BUZZER') q.content.body.steps.ar = ['أي منتخب فاز في 2010؟'];
    expect(problemsOf(q)).toContain('same number of steps');
  });

  it('requires a NUMBER buzzer to carry its number and no entities', () => {
    const q = buzzer();
    if (q.content.body.gameType === 'BUZZER') q.content.body.answerKind = 'NUMBER';
    expect(problemsOf(q)).toContain('needs answerNumber');
    expect(problemsOf(q)).toContain('takes no answer entities');
  });

  it('requires the career player to be an accepted answer, and spells in date order', () => {
    const q = career();
    q.content.answers = [{ slot: 0, entities: ['wd:nani'] }];
    if (q.content.body.gameType === 'CAREER') q.content.body.spells.reverse();
    expect(problemsOf(q)).toContain('player must be one of the accepted answers');
    expect(problemsOf(q)).toContain('out of date order');
  });

  it('requires every grid cell to have a valid player', () => {
    const q = grid();
    q.content.answers = q.content.answers.filter((answer) => answer.slot !== 4);
    expect(problemsOf(q)).toContain('grid cell 4 has no valid player');
  });

  it('plays career and grid in every locale, a buzzer only in the locales it has text for', () => {
    const q = buzzer();
    if (q.content.body.gameType === 'BUZZER') delete q.content.body.steps.ar;
    expect(localesOfQuestion(q.content)).toEqual(['en']);
    expect(localesOfQuestion(career().content)).toEqual(['ar', 'en']);
  });
});

describe('catalog references', () => {
  const catalog: Record<string, KnownEntity> = {
    'wd:spain': { kind: 'NATIONAL_TEAM', names: { en: 'Spain', ar: 'إسبانيا' } },
    'wd:ronaldo': { kind: 'PLAYER', names: { en: 'Cristiano Ronaldo', ar: 'كريستيانو رونالدو' } },
    'wd:sporting': { kind: 'CLUB', names: { en: 'Sporting CP', ar: 'سبورتنج' } },
    'wd:united': { kind: 'PLAYER', names: { en: 'Not a club', ar: 'ليس ناديا' } },
  };
  const find = (ref: string) => catalog[ref];

  it('reports missing entities and wrong kinds', () => {
    const problems = findCatalogReferenceProblems(career().content, find).join('\n');
    expect(problems).toContain('spell 2 club wd:united is a PLAYER, expected CLUB');
    expect(findCatalogReferenceProblems(grid().content, find)[0]).toContain('is not in the answer catalog');
  });

  it('requires the IMPOSTER secret to be a catalog player', () => {
    const imposter = question({
      body: { gameType: 'IMPOSTER', secret: 'wd:sporting' },
      answers: [{ slot: 0, entities: ['wd:sporting'] }],
    });
    expect(findCatalogReferenceProblems(imposter.content, find).join('\n')).toContain(
      'secret wd:sporting is a CLUB, expected PLAYER',
    );
  });

  it('checks each thread answer against the kind of its own room', () => {
    const rooms = (['CLUB', 'PLAYER', 'COUNTRY'] as const).map((answerKind, index) => ({
      hop: 'HOP',
      answerKind,
      text: { en: 'Q?' },
      jumpText: index === 2 ? null : { en: 'J?' },
    }));
    const thread = question({
      body: { gameType: 'THREAD', rooms },
      answers: ['wd:sporting', 'wd:ronaldo', 'wd:spain'].map((entity, slot) => ({ slot, entities: [entity] })),
    });
    const problems = findCatalogReferenceProblems(thread.content, find).join('\n');
    expect(problems).toContain('answer (slot 2) wd:spain is a NATIONAL_TEAM, expected COUNTRY');
    expect(problems).not.toContain('slot 0');
    expect(problems).not.toContain('slot 1');
  });

  it('requires every bridge club to be a catalog club', () => {
    const board = question({
      body: { gameType: 'BRIDGE', size: 3, clubs: ['wd:sporting', 'wd:united', 'wd:nowhere'] },
      answers: [],
    });
    const problems = findCatalogReferenceProblems(board.content, find).join('\n');
    expect(problems).toContain('board club 2 wd:united is a PLAYER, expected CLUB');
    expect(problems).toContain('board club 3 wd:nowhere is not in the answer catalog');
    expect(problems).not.toContain('board club 1');
  });

  it('requires every siege cell club to be a catalog club and answers to be players', () => {
    const cells = ['wd:sporting', 'wd:united', 'wd:nowhere'].map((id, index) => ({
      club: { id, name: { en: `Club ${String(index)}`, ar: `نادي ${String(index)}` } },
      kind: 'UCL_WINNER' as const,
      title: { en: `Title ${String(index)}`, ar: `عنوان ${String(index)}` },
      threshold: null,
    }));
    const board = question({
      body: { gameType: 'SIEGE', size: 3, cells },
      answers: [
        { slot: 0, entities: ['wd:ronaldo'] },
        { slot: 1, entities: ['wd:sporting'] },
      ],
    });
    const problems = findCatalogReferenceProblems(board.content, find).join('\n');
    expect(problems).toContain('siege cell 2 club wd:united is a PLAYER, expected CLUB');
    expect(problems).toContain('siege cell 3 club wd:nowhere is not in the answer catalog');
    expect(problems).toContain('answer (slot 1) wd:sporting is a CLUB, expected PLAYER');
    expect(problems).not.toContain('siege cell 1');
  });

  it('reports a buzzer whose text contains the answer name, in any locale', () => {
    const q = buzzer();
    if (q.content.body.gameType === 'BUZZER') q.content.body.steps.ar = ['هل فازت', 'إسبانيا في 2010؟'];
    expect(findCatalogReferenceProblems(q.content, find)).toEqual(['the ar question gives away the answer "إسبانيا"']);
  });
});

describe('content hash of game content', () => {
  it('ignores the order of answer slots and of entities inside a slot', () => {
    const a = grid();
    const b = grid();
    b.content.answers = [...b.content.answers].reverse();
    b.content.answers[0] = { slot: b.content.answers[0].slot, entities: ['wd:x', 'wd:player8'] };
    a.content.answers[8] = { slot: 8, entities: ['wd:player8', 'wd:x'] };
    expect(computeContentHash(b.content)).toBe(computeContentHash(a.content));
  });

  it('changes when an accepted answer is added', () => {
    const a = career();
    const b = career();
    b.content.answers[0].entities.push('wd:nani');
    expect(computeContentHash(b.content)).not.toBe(computeContentHash(a.content));
  });
});
