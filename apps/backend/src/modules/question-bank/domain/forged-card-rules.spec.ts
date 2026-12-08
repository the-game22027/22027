import type { BundleQuestion, ForgedCardContent, GameContent } from './question-content';
import { listEntityReferencesOfBody, toEngineBody } from './engine-content';
import { FORGED_SLOTS, FORGED_SLOTS_PER_CARD, findQuestionProblems } from './question-rules';

type GameQuestion = BundleQuestion & { content: GameContent };

const LINES = ['GK', 'DEF', 'MID', 'FWD'] as const;
const shown = (team: string) => LINES.map((_, index) => `wd:${team}${index}`);
const HOME_SHOWN = shown('tot');
const AWAY_SHOWN = shown('liv');
const HOME_OTHER = ['wd:totextra'];
const AWAY_OTHER = ['wd:livextra'];
const HOME_BENCH = ['wd:totbench'];
const AWAY_BENCH = ['wd:origi'];

const card = (): ForgedCardContent => ({
  title: { en: 'UEFA Champions League 2018-19, final', ar: 'نهائي دوري أبطال أوروبا 2018-19' },
  date: '2019-06-01',
  home: 'wd:tottenham',
  away: 'wd:liverpool',
  score: { home: 0, away: 2, extraTime: false, shootout: null },
  goals: [
    { minute: 2, team: 'AWAY', scorer: 'wd:liv3', assist: null, penalty: true, ownGoal: false },
    { minute: 87, team: 'AWAY', scorer: 'wd:origi', assist: 'wd:livextra', penalty: false, ownGoal: false },
  ],
  lineups: {
    home: {
      starters: HOME_SHOWN.map((player, index) => ({
        player,
        shirtNumber: index + 1,
        line: LINES[index] ?? 'MID',
        captain: index === 0,
      })),
      otherStarters: HOME_OTHER,
      bench: HOME_BENCH,
    },
    away: {
      starters: AWAY_SHOWN.map((player, index) => ({
        player,
        shirtNumber: index + 1,
        line: LINES[index] ?? 'MID',
        captain: index === 2,
      })),
      otherStarters: AWAY_OTHER,
      bench: AWAY_BENCH,
    },
  },
});

const answersOf = (content: ForgedCardContent, offset: number) => {
  const squad = (side: 'home' | 'away') => [
    ...content.lineups[side].starters.map((starter) => starter.player),
    ...(content.lineups[side].otherStarters ?? []),
    ...content.lineups[side].bench,
  ];
  const starters = (side: 'home' | 'away') => content.lineups[side].starters.map((starter) => starter.player);
  return [
    { slot: offset + FORGED_SLOTS.squad.HOME, entities: squad('home') },
    { slot: offset + FORGED_SLOTS.squad.AWAY, entities: squad('away') },
    { slot: offset + FORGED_SLOTS.bench.HOME, entities: content.lineups.home.bench },
    { slot: offset + FORGED_SLOTS.bench.AWAY, entities: content.lineups.away.bench },
    { slot: offset + FORGED_SLOTS.starters.HOME, entities: starters('home') },
    { slot: offset + FORGED_SLOTS.starters.AWAY, entities: starters('away') },
  ];
};

/** A line of two cards; `change` edits the first one. */
const questionOf = (change: (content: ForgedCardContent) => void = () => {}): GameQuestion => {
  const first = card();
  change(first);
  const second = card();
  return {
    externalKey: 'forged:test',
    content: {
      type: 'GAME',
      category: 'lineups',
      difficulty: 1,
      validUntil: null,
      body: { gameType: 'FORGED', cards: [first, second] },
      answers: [...answersOf(first, 0), ...answersOf(second, FORGED_SLOTS_PER_CARD)],
    },
    provenance: { facts: [], sources: ['test'], licenses: [], kbVersion: 'none' },
    reviewedLocales: [],
    topics: [],
  };
};

const problemsOf = (question: GameQuestion) => findQuestionProblems(question, new Set(['lineups'])).join('\n');

describe('FORGED card rules (08 §26.6)', () => {
  it('accepts a complete card', () => {
    expect(problemsOf(questionOf())).toBe('');
  });

  it('needs 4 starters, one per line (GK, DEF, MID, FWD), one captain and a bench on each side', () => {
    expect(problemsOf(questionOf((c) => (c.lineups.home.starters[1].line = 'MID')))).toContain('one starter per line');
    expect(problemsOf(questionOf((c) => c.lineups.home.starters.pop()))).toContain('the home side has 4 starters');
    expect(problemsOf(questionOf((c) => (c.lineups.home.starters[1].captain = true)))).toContain('one captain');
    expect(problemsOf(questionOf((c) => (c.lineups.away.bench = [])))).toContain('the away side has a bench');
  });

  it('needs the goals to add up to the score', () => {
    expect(problemsOf(questionOf((c) => c.goals.pop()))).toContain('the goals add up to the score');
  });

  it('needs every scorer and assister in his squad, but not an own goal scorer', () => {
    const stranger = (c: ForgedCardContent) => (c.goals[1].scorer = 'wd:stranger');
    expect(problemsOf(questionOf(stranger))).toContain('is not in his squad');
    const ownGoal = (c: ForgedCardContent) => Object.assign(c.goals[1], { scorer: 'wd:tot3', ownGoal: true });
    expect(problemsOf(questionOf(ownGoal))).toBe('');
  });

  it('needs exactly two cards', () => {
    const question = questionOf();
    if (question.content.body.gameType !== 'FORGED') throw new Error('a FORGED body');
    question.content.body.cards.pop();
    question.content.answers = question.content.answers.filter((answer) => answer.slot < FORGED_SLOTS_PER_CARD);
    expect(problemsOf(question)).toContain('a forged line has 2 cards');
  });

  it('needs the six slots of each card to hold exactly the squads, benches and starters', () => {
    const question = questionOf();
    question.content.answers = question.content.answers.map((answer) =>
      answer.slot === FORGED_SLOTS.bench.HOME ? { ...answer, entities: ['wd:tot0'] } : answer,
    );
    expect(problemsOf(question)).toContain('card 0: slot 2 must hold exactly the home bench');
  });
});

describe('FORGED engine body', () => {
  it('turns every reference into an entity id and keeps only the battle locales', () => {
    const { body } = questionOf().content;
    const refs = listEntityReferencesOfBody(body);
    expect(refs).toEqual(
      expect.arrayContaining(['wd:tottenham', 'wd:liverpool', 'wd:origi', 'wd:livextra', 'wd:totbench']),
    );
    const body2 = toEngineBody(body, (ref) => `id:${ref}`, ['ar']);
    if (body2.gameType !== 'FORGED') throw new Error('a FORGED body');
    const engine = body2.cards[0];
    expect(body2.cards).toHaveLength(2);
    expect(engine.title).toEqual({ ar: 'نهائي دوري أبطال أوروبا 2018-19' });
    expect(engine.homeEntityId).toBe('id:wd:tottenham');
    expect(engine.goals[1]).toMatchObject({ scorerEntityId: 'id:wd:origi', assistEntityId: 'id:wd:livextra' });
    expect(engine.lineups.away.otherStarterEntityIds).toEqual(['id:wd:livextra']);
    expect(engine.lineups.away.benchEntityIds).toEqual(['id:wd:origi']);
    expect(engine.lineups.away.starters[2]).toMatchObject({ playerEntityId: 'id:wd:liv2', captain: true });
  });
});
