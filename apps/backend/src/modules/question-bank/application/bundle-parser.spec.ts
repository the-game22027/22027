import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { InvalidBundleError } from '../domain/question-bank-errors';
import { type BundleFiles, computeChecksum, parseBundle } from './bundle-parser';

const line = (externalKey = 'wc_winner:2010'): Record<string, unknown> => ({
  externalKey,
  type: 'SINGLE_CHOICE',
  category: 'world-cup',
  difficulty: 2,
  locales: { en: { text: 'Who won the 2010 World Cup?' } },
  options: [
    { position: 1, isCorrect: true, locales: { en: 'Spain' } },
    { position: 2, isCorrect: false, locales: { en: 'Netherlands' } },
  ],
  provenance: { facts: [], sources: ['hand-written'], licenses: [], kbVersion: 'none' },
  humanReviewed: { en: true },
});

const files = (lines: string[], manifest: Record<string, unknown> = {}): BundleFiles => {
  const questionsJsonl = Buffer.from(lines.map((text) => `${text}\n`).join(''));
  return {
    questionsJsonl,
    manifestJson: JSON.stringify({
      bundleVersion: 'dev-0001',
      kbVersion: 'none',
      generatorVersion: 'test',
      questionCount: lines.length,
      checksum: computeChecksum(questionsJsonl),
      categories: [{ slug: 'world-cup', names: { en: 'World Cup' } }],
      ...manifest,
    }),
  };
};

const problemsOf = (bundle: BundleFiles): string => {
  try {
    parseBundle(bundle);
  } catch (error) {
    if (error instanceof InvalidBundleError) return error.problems.join('\n');
    throw error;
  }
  throw new Error('expected the bundle to be invalid');
};

describe('parseBundle', () => {
  it('turns a valid bundle into questions', () => {
    const { manifest, questions } = parseBundle(files([JSON.stringify(line())]));
    expect(manifest.bundleVersion).toBe('dev-0001');
    expect(questions).toEqual([
      expect.objectContaining({
        externalKey: 'wc_winner:2010',
        reviewedLocales: ['en'],
        content: expect.objectContaining({
          locales: { en: { text: 'Who won the 2010 World Cup?', explanation: null } },
          validUntil: null,
        }) as unknown,
      }),
    ]);
  });

  it.each<[string, BundleFiles, string]>([
    ['a manifest that is not JSON', { ...files([]), manifestJson: '{' }, 'manifest.json is not valid JSON'],
    ['a wrong checksum', files([JSON.stringify(line())], { checksum: `sha256:${'0'.repeat(64)}` }), 'checksum'],
    ['a line that is not JSON', files(['{oops']), 'line 1: not valid JSON'],
    ['an unknown field', files([JSON.stringify({ ...line(), answer: 'Spain' })]), 'line 1: (root): Unrecognized key'],
    ['an unknown locale', files([JSON.stringify({ ...line(), locales: { fr: { text: 'Qui?' } } })]), 'line 1: locales'],
    ['a wrong question count', files([JSON.stringify(line())], { questionCount: 2 }), 'says 2 questions'],
    ['a repeated key', files([JSON.stringify(line()), JSON.stringify(line())]), 'appears more than once'],
    ['a broken rule', files([JSON.stringify({ ...line(), difficulty: 0 })]), 'line 1: difficulty'],
  ])('reports %s', (_name, bundle, expected) => {
    expect(problemsOf(bundle)).toContain(expected);
  });

  it('lists the problems of every line, not only the first', () => {
    const problems = problemsOf(files(['{oops', JSON.stringify({ ...line('b'), difficulty: 0 })]));
    expect(problems).toContain('line 1');
    expect(problems).toContain('line 2');
  });

  it('accepts the hand-written dev bundle in data/bundles', () => {
    const dir = join(process.cwd(), '../../data/bundles/dev-0001');
    const { questions } = parseBundle({
      manifestJson: readFileSync(join(dir, 'manifest.json'), 'utf8'),
      questionsJsonl: readFileSync(join(dir, 'questions.jsonl')),
    });
    expect(questions).toHaveLength(50);
  });
});

describe('parseBundle with game content and a catalog', () => {
  const catalogLine = (externalRef: string, kind = 'PLAYER', extra: Record<string, unknown> = {}) =>
    JSON.stringify({
      externalRef,
      kind,
      names: { en: 'Cristiano Ronaldo', ar: 'كريستيانو رونالدو' },
      aliases: { en: ['CR7'], ar: [] },
      popularity: 400,
      search: ['cristiano ronaldo', 'cr7'],
      ...extra,
    });
  const careerLine = (content: Record<string, unknown> = {}) =>
    JSON.stringify({
      externalKey: 'career:ronaldo',
      type: 'GAME',
      gameType: 'CAREER',
      category: 'world-cup',
      difficulty: 1,
      content: {
        player: 'wikidata:Q11571',
        spells: [
          { club: 'wikidata:Q75729', fromYear: 2002, toYear: 2003 },
          { club: 'wikidata:Q18656', fromYear: 2003, toYear: 2009, loan: false },
        ],
        ...content,
      },
      answers: [{ slot: 0, entities: ['wikidata:Q11571'] }],
      provenance: { facts: [], sources: ['wikidata'], licenses: ['CC0-1.0'], kbVersion: 'none' },
      humanReviewed: { en: true, ar: true },
    });
  const withCatalog = (questionLines: string[], catalogLines: string[], manifest: Record<string, unknown> = {}) => {
    const catalogJsonl = Buffer.from(catalogLines.map((text) => `${text}\n`).join(''));
    return { ...files(questionLines, { catalogChecksum: computeChecksum(catalogJsonl), ...manifest }), catalogJsonl };
  };

  it('reads game lines and the catalog', () => {
    const { questions, catalog } = parseBundle(withCatalog([careerLine()], [catalogLine('wikidata:Q11571')]));
    expect(questions[0].content).toMatchObject({
      type: 'GAME',
      body: { gameType: 'CAREER', spells: [{ loan: false }, { loan: false }] },
    });
    expect(catalog).toEqual([
      expect.objectContaining({ externalRef: 'wikidata:Q11571', searchForms: ['cristiano ronaldo', 'cr7'] }),
    ]);
  });

  it('reads name words, and gives none to a catalog made before them (ADR-0021)', () => {
    const nameWords = [{ form: 'cristiano', sharedBy: 1 }];
    const { catalog } = parseBundle(
      withCatalog(
        [careerLine()],
        [catalogLine('wikidata:Q11571', 'PLAYER', { nameWords }), catalogLine('wikidata:Q1', 'PLAYER')],
      ),
    );
    expect(catalog.map((entity) => entity.nameWords)).toEqual([nameWords, []]);
  });

  describe('logoUrl', () => {
    const parseWithLogo = (kind: string, logoUrl?: unknown) =>
      withCatalog([careerLine()], [catalogLine('wikidata:Q1', kind, logoUrl === undefined ? {} : { logoUrl })]);

    it('reads an https logo on a club, and none on a line without it', () => {
      const url = 'https://upload.wikimedia.org/crest.svg';
      expect(parseBundle(parseWithLogo('CLUB', url)).catalog[0]?.logoUrl).toBe(url);
      expect(parseBundle(parseWithLogo('CLUB')).catalog[0]?.logoUrl).toBeUndefined();
    });

    it('refuses an http logo', () => {
      expect(problemsOf(parseWithLogo('CLUB', 'http://example.com/a.svg'))).toContain(
        'logoUrl must be an https:// URL',
      );
    });

    it('refuses a logo over 500 characters', () => {
      expect(problemsOf(parseWithLogo('CLUB', `https://example.com/${'a'.repeat(490)}`))).toContain(
        'logoUrl must be at most 500 characters',
      );
    });

    it('refuses a logo on a player', () => {
      expect(problemsOf(parseWithLogo('PLAYER', 'https://example.com/a.svg'))).toContain(
        'logoUrl is only allowed on CLUB, NATIONAL_TEAM and COUNTRY entities',
      );
    });
  });

  it('reports problems inside the game content with their path', () => {
    expect(problemsOf(files([careerLine({ player: 'not a ref' })]))).toContain('line 1: content.player');
  });

  it('reports a catalog that does not match its checksum, a repeated entity and a NUMBER entity', () => {
    const bundle = withCatalog([careerLine()], [catalogLine('wikidata:Q1'), catalogLine('wikidata:Q1')], {
      catalogChecksum: `sha256:${'0'.repeat(64)}`,
    });
    const problems = problemsOf(bundle);
    expect(problems).toContain('catalog.jsonl does not match the manifest catalogChecksum');
    expect(problems).toContain('wikidata:Q1 appears more than once');
    expect(problemsOf(withCatalog([careerLine()], [catalogLine('wikidata:Q2', 'NUMBER')]))).toContain('kind');
  });

  it('requires the catalog file and its checksum to come together', () => {
    const catalogJsonl = Buffer.from(`${catalogLine('wikidata:Q1')}\n`);
    expect(problemsOf({ ...files([careerLine()]), catalogJsonl })).toContain('has no catalogChecksum');
    expect(problemsOf(files([careerLine()], { catalogChecksum: computeChecksum(catalogJsonl) }))).toContain(
      'has no catalog.jsonl',
    );
  });
});

describe('parseBundle with a ONE_TWO link graph', () => {
  const seedLine = (content: Record<string, unknown> = { seed: 'wikidata:Q10' }, answers: unknown[] = []) =>
    JSON.stringify({
      externalKey: 'one-two:Q10',
      type: 'GAME',
      gameType: 'ONE_TWO',
      category: 'world-cup',
      difficulty: 2,
      content,
      answers,
      provenance: { facts: [], sources: ['transfermarkt'], licenses: ['CC0-1.0'], kbVersion: 'none' },
    });
  const link = { from: 'wikidata:Q10', type: 'FACED_IN_FINAL', to: 'wikidata:Q20', match: 'ucl:2013-14:FINAL' };
  const match = { key: 'ucl:2013-14:FINAL', evidence: { en: '2014 final', ar: 'نهائي 2014' } };
  const jsonl = (items: unknown[]) => Buffer.from(items.map((item) => `${JSON.stringify(item)}\n`).join(''));
  const withGraph = (
    links: unknown[] = [link],
    matches: unknown[] = [match],
    manifest: Record<string, unknown> = {},
  ) => {
    const linksJsonl = jsonl(links);
    const linkMatchesJsonl = jsonl(matches);
    return {
      ...files([seedLine()], {
        linkCount: links.length,
        linksChecksum: computeChecksum(linksJsonl),
        linkMatchesChecksum: computeChecksum(linkMatchesJsonl),
        ...manifest,
      }),
      linksJsonl,
      linkMatchesJsonl,
    };
  };

  it('reads seed lines and the graph', () => {
    const { questions, linkGraph } = parseBundle(withGraph());
    expect(questions[0].content).toMatchObject({ body: { gameType: 'ONE_TWO', seed: 'wikidata:Q10' } });
    expect(linkGraph).toEqual({ links: [link], matches: [match] });
  });

  it('has no graph when the bundle carries none', () => {
    expect(parseBundle(files([seedLine()])).linkGraph).toBeNull();
  });

  it('reads a BRIDGE board line and refuses a malformed one', () => {
    const clubs = Array.from({ length: 9 }, (_, index) => `wikidata:Q${100 + index}`);
    const boardLine = (content: Record<string, unknown>) =>
      JSON.stringify({ ...JSON.parse(seedLine()), externalKey: 'bridge:1', gameType: 'BRIDGE', content });
    expect(parseBundle(files([boardLine({ size: 3, clubs })])).questions[0].content).toMatchObject({
      body: { gameType: 'BRIDGE', size: 3, clubs },
    });
    expect(problemsOf(files([boardLine({ size: 3 })]))).toContain('clubs');
    expect(problemsOf(files([boardLine({ size: 3, clubs, seed: 'wikidata:Q1' })]))).toContain('seed');
  });

  it('reads a SIEGE board line, normalizes missing threshold to null, and refuses unknown kinds', () => {
    const cells = Array.from({ length: 9 }, (_, index) => ({
      club: { id: `wikidata:Q${100 + index}`, name: { en: `Club ${String(index)}`, ar: `نادي ${String(index)}` } },
      kind: index === 0 ? 'LEAGUE_GOALS' : 'UCL_WINNER',
      title: { en: `Cell ${String(index)}`, ar: `خانة ${String(index)}` },
      ...(index === 0 ? { threshold: 100 } : {}),
    }));
    const answers = Array.from({ length: 9 }, (_, slot) => ({ slot, entities: ['wikidata:Q10'] }));
    const siegeLine = (content: Record<string, unknown>) =>
      JSON.stringify({ ...JSON.parse(seedLine()), externalKey: 'siege:1', gameType: 'SIEGE', content, answers });
    const parsed = parseBundle(files([siegeLine({ size: 3, cells })])).questions[0].content;
    expect(parsed).toMatchObject({
      body: {
        gameType: 'SIEGE',
        size: 3,
        cells: [
          expect.objectContaining({ kind: 'LEAGUE_GOALS', threshold: 100 }),
          expect.objectContaining({ threshold: null }),
          ...Array(7).fill(expect.anything()),
        ],
      },
    });
    expect(
      problemsOf(files([siegeLine({ size: 3, cells: [{ ...cells[0], kind: 'UNKNOWN_KIND' }, ...cells.slice(1)] })])),
    ).toContain('content.cells.0.kind');
  });

  it('reads a LINEUP line with both teams and refuses a logo that is not https', () => {
    const team = (logoUrl: string | null) => ({ names: { en: 'Liverpool', ar: 'ليفربول' }, logoUrl });
    const lineupLine = (logoUrl: string | null) =>
      JSON.stringify({
        ...JSON.parse(seedLine()),
        externalKey: 'lineup:1',
        gameType: 'LINEUP',
        content: {
          title: { en: 'Liverpool against Spurs', ar: 'ليفربول أمام توتنهام' },
          matchLine: { en: 'final (2–0)', ar: 'النهائي (2–0)' },
          team: team(logoUrl),
          opponent: team(null),
          slots: Array.from({ length: 11 }, (_, index) => ({
            line: index === 0 ? 'GK' : 'MID',
            role: null,
            shirtNumber: index + 1,
            captain: false,
            player: `wikidata:Q${String(100 + index)}`,
          })),
          shown: ['wikidata:Q101', 'wikidata:Q1', 'wikidata:Q102'],
          fake: 'wikidata:Q1',
        },
        answers: [
          { slot: 0, entities: Array.from({ length: 11 }, (_, index) => `wikidata:Q${String(100 + index)}`) },
          { slot: 1, entities: ['wikidata:Q1'] },
        ],
      });
    expect(parseBundle(files([lineupLine('https://upload.wikimedia.org/l.png')])).questions[0].content).toMatchObject({
      body: {
        gameType: 'LINEUP',
        team: { logoUrl: 'https://upload.wikimedia.org/l.png' },
        opponent: { logoUrl: null },
      },
    });
    expect(problemsOf(files([lineupLine('http://example.test/l.png')]))).toContain('content.team.logoUrl');
  });

  it('reads an IMPOSTER line with its secret and refuses round text', () => {
    const imposterLine = (content: Record<string, unknown>) =>
      JSON.stringify({
        ...JSON.parse(seedLine()),
        externalKey: 'imposter:1',
        gameType: 'IMPOSTER',
        content,
        answers: [{ slot: 0, entities: ['wikidata:Q1'] }],
      });
    expect(parseBundle(files([imposterLine({ secret: 'wikidata:Q1' })])).questions[0].content).toMatchObject({
      body: { gameType: 'IMPOSTER', secret: 'wikidata:Q1' },
    });
    expect(problemsOf(files([imposterLine({ secret: 'wikidata:Q1', text: { en: 'Who?' } })]))).toContain('text');
  });

  it('reads a THREAD line with its rooms and refuses a room without its answer kind', () => {
    const rooms = [
      { hop: 'FINAL_WINNER', answerKind: 'CLUB', text: { en: 'Who won?' }, jumpText: { en: 'Jump?' } },
      { hop: 'CAPTAIN', answerKind: 'PLAYER', text: { en: 'Captain?' }, jumpText: { en: 'Jump?' } },
      { hop: 'NATIONALITY', answerKind: 'COUNTRY', text: { en: 'Country?' }, jumpText: null },
    ];
    const threadLine = (content: Record<string, unknown>) =>
      JSON.stringify({
        ...JSON.parse(seedLine()),
        externalKey: 'thread:1',
        gameType: 'THREAD',
        content,
        answers: ['wikidata:Q1', 'wikidata:Q2', 'wikidata:Q3'].map((entity, slot) => ({ slot, entities: [entity] })),
      });
    expect(parseBundle(files([threadLine({ rooms })])).questions[0].content).toMatchObject({
      body: { gameType: 'THREAD', rooms },
    });
    const withoutKind = rooms.map(({ hop, text, jumpText }) => ({ hop, text, jumpText }));
    expect(problemsOf(files([threadLine({ rooms: withoutKind })]))).toContain('answerKind');
  });

  it('refuses a seed with answer slots: its answers come from the graph', () => {
    expect(problemsOf(files([seedLine(undefined, [{ slot: 0, entities: ['wikidata:Q20'] }])]))).toContain(
      'a one-two seed has no answer slots',
    );
  });

  it('reports a graph whose files, checksums and counts do not agree', () => {
    expect(problemsOf(withGraph([link], [match], { linksChecksum: `sha256:${'0'.repeat(64)}` }))).toContain(
      'links.jsonl does not match the manifest linksChecksum',
    );
    expect(problemsOf(withGraph([link], [match], { linkCount: 2 }))).toContain('the manifest says 2 links');
    expect(problemsOf(withGraph([link], [match, match]))).toContain('ucl:2013-14:FINAL appears more than once');
    expect(problemsOf(withGraph([{ ...link, type: 'TEAMMATES' }]))).toContain('links.jsonl line 1: type');
    const { linksJsonl, ...withoutLinks } = withGraph();
    expect(linksJsonl).toBeDefined();
    expect(problemsOf(withoutLinks)).toContain('a link graph needs linkCount');
  });
});

describe('parseBundle with HIGH_PRESS cards and player facts', () => {
  const pressLine = (content: Record<string, unknown> = { baseCardId: 'club:Q8682' }, answers: unknown[] = []) =>
    JSON.stringify({
      externalKey: 'high-press:club:Q8682',
      type: 'GAME',
      gameType: 'HIGH_PRESS',
      category: 'world-cup',
      difficulty: 3,
      content,
      answers,
      provenance: { facts: [], sources: ['wikidata'], licenses: ['CC0-1.0'], kbVersion: 'none' },
    });
  const card = {
    cardId: 'club:Q8682',
    group: 'CLUB',
    parentCardId: null,
    labels: { en: 'Played for Real Madrid', ar: 'لعب في ريال مدريد' },
    entityRef: 'wikidata:Q8682',
  };
  const fact = {
    externalRef: 'wikidata:Q184586',
    eligible: true,
    cards: ['club:Q8682'],
    evidence: { 'club:Q8682': { en: 'Real Madrid 2013–2022', ar: 'ريال مدريد 2013–2022' } },
  };
  const jsonl = (items: unknown[]) => Buffer.from(items.map((item) => `${JSON.stringify(item)}\n`).join(''));
  const withPress = (cards: unknown[] = [card], facts: unknown[] = [fact], manifest: Record<string, unknown> = {}) => {
    const pressCardsJsonl = jsonl(cards);
    const playerFactsJsonl = jsonl(facts);
    return {
      ...files([pressLine()], {
        pressCardCount: cards.length,
        pressCardsChecksum: computeChecksum(pressCardsJsonl),
        playerFactCount: facts.length,
        playerFactsChecksum: computeChecksum(playerFactsJsonl),
        ...manifest,
      }),
      pressCardsJsonl,
      playerFactsJsonl,
    };
  };

  it('reads base-card rounds, the cards and the facts', () => {
    const { questions, pressFacts } = parseBundle(withPress());
    expect(questions[0].content).toMatchObject({ body: { gameType: 'HIGH_PRESS', baseCardId: 'club:Q8682' } });
    expect(pressFacts).toEqual({ cards: [card], facts: [fact] });
    expect(parseBundle(files([pressLine()])).pressFacts).toBeNull();
  });

  it.each<[string, () => BundleFiles, string]>([
    [
      'stored answers on a round',
      () => files([pressLine(undefined, [{ slot: 0, entities: ['wikidata:Q1'] }])]),
      'no answer slots',
    ],
    ['a round without a base card', () => files([pressLine({})]), 'baseCardId'],
    ['only one of the two files', () => ({ ...withPress(), playerFactsJsonl: undefined }), 'need pressCardCount'],
    [
      'a changed cards file',
      () => withPress([card], [fact], { pressCardsChecksum: `sha256:${'0'.repeat(64)}` }),
      'pressCardsChecksum',
    ],
    ['a wrong player count', () => withPress([card], [fact], { playerFactCount: 2 }), 'says 2 players'],
    ['an unknown group', () => withPress([{ ...card, group: 'TEAMMATE' }]), 'press-cards.jsonl line 1: group'],
    ['a label in one language', () => withPress([{ ...card, labels: { en: 'Real' } }]), 'labels.ar'],
  ])('refuses %s', (_name, bundle, problem) => {
    expect(problemsOf(bundle())).toContain(problem);
  });
});
