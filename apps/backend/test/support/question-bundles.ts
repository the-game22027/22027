import { randomUUID } from 'node:crypto';
import { computeChecksum } from '../../src/modules/question-bank/application/bundle-parser';

/** Bundle files for question-bank integration tests (07 §5.4). */

// Importing a catalog hides every active entity it does not list, so each test builds its own entities.
export const entitySet = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string, arabic: string) => ({
    externalRef: `test:${name}-${id}`,
    kind,
    names: { en: `${name} ${id}`, ar: `${arabic} ${id}` },
    aliases: { en: [`${name}-alias`], ar: [] as string[] },
    popularity: 10,
    search: [`${name.toLowerCase()} ${id}`],
    nameWords: [{ form: `${name.toLowerCase()}${id}`, sharedBy: 1 }],
  });
  return {
    ronaldo: entity('Ronaldo', 'PLAYER', 'رونالدو'),
    nani: entity('Nani', 'PLAYER', 'ناني'),
    sporting: entity('Sporting', 'CLUB', 'سبورتنج'),
    united: entity('United', 'CLUB', 'يونايتد'),
    spain: entity('Spain', 'NATIONAL_TEAM', 'إسبانيا'),
  };
};
export type Entities = ReturnType<typeof entitySet>;

export const common = (key: string, reviewed = { en: true, ar: true }) => ({
  externalKey: key,
  type: 'GAME',
  category: 'players',
  difficulty: 2,
  provenance: { facts: [], sources: ['test'], licenses: ['CC0-1.0'], kbVersion: 'none' },
  validUntil: null,
  humanReviewed: reviewed,
});

export const careerLine = (key: string, e: Entities, extraSpell = false) => ({
  ...common(key),
  gameType: 'CAREER',
  content: {
    player: e.ronaldo.externalRef,
    spells: [
      { club: e.sporting.externalRef, fromYear: 2002, toYear: 2003, loan: false },
      { club: e.united.externalRef, fromYear: 2003, toYear: 2009, loan: false },
      ...(extraSpell ? [{ club: e.united.externalRef, fromYear: 2021, toYear: 2022, loan: false }] : []),
    ],
  },
  answers: [{ slot: 0, entities: [e.ronaldo.externalRef] }],
});

export const buzzerLine = (
  key: string,
  e: Entities,
  steps = ['Which country', 'won the', '2010', 'World Cup?'],
  reviewed = { en: true, ar: false },
) => ({
  ...common(key, reviewed),
  gameType: 'BUZZER',
  content: {
    answerKind: 'NATIONAL_TEAM',
    steps: { en: steps, ar: ['أي منتخب', 'فاز', 'بكأس العالم', '2010؟'] },
  },
  answers: [{ slot: 0, entities: [e.spain.externalRef] }],
});

export const whoLine = (key: string, e: Entities) => ({
  ...common(key),
  gameType: 'WHO_IS_PLAYER',
  content: {
    player: e.ronaldo.externalRef,
    clues: [
      { kind: 'BIRTH_YEAR', text: { en: 'Born in 1985', ar: 'من مواليد 1985' } },
      { kind: 'CLUB_COUNT', text: { en: 'Senior clubs: 6', ar: 'عدد أنديته: 6' } },
      { kind: 'FIRST_CLUB', text: { en: 'Started his senior career at Sporting', ar: 'بدأ مسيرته مع سبورتنج' } },
    ],
  },
  answers: [{ slot: 0, entities: [e.ronaldo.externalRef] }],
});

const jsonl = (items: readonly object[]) => Buffer.from(items.map((value) => JSON.stringify(value)).join('\n') + '\n');

export const bundle = (
  bundleVersion: string,
  lines: object[],
  catalog?: object[],
  graph?: { links: object[]; matches: object[] },
  press?: { cards: object[]; facts: object[] },
) => {
  const questionsJsonl = jsonl(lines);
  const pressCardsJsonl = press ? jsonl(press.cards) : undefined;
  const playerFactsJsonl = press ? jsonl(press.facts) : undefined;
  const catalogJsonl = catalog ? jsonl(catalog) : undefined;
  const linksJsonl = graph ? jsonl(graph.links) : undefined;
  const linkMatchesJsonl = graph ? jsonl(graph.matches) : undefined;
  const manifest = {
    bundleVersion,
    kbVersion: 'none',
    generatorVersion: 'test',
    questionCount: lines.length,
    checksum: computeChecksum(questionsJsonl),
    ...(catalogJsonl ? { catalogChecksum: computeChecksum(catalogJsonl) } : {}),
    ...(graph && linksJsonl && linkMatchesJsonl
      ? {
          linkCount: graph.links.length,
          linksChecksum: computeChecksum(linksJsonl),
          linkMatchesChecksum: computeChecksum(linkMatchesJsonl),
        }
      : {}),
    ...(press && pressCardsJsonl && playerFactsJsonl
      ? {
          pressCardCount: press.cards.length,
          pressCardsChecksum: computeChecksum(pressCardsJsonl),
          playerFactCount: press.facts.length,
          playerFactsChecksum: computeChecksum(playerFactsJsonl),
        }
      : {}),
    categories: [{ slug: 'players', names: { en: 'Players', ar: 'لاعبون' } }],
  };
  return {
    manifestJson: JSON.stringify(manifest),
    questionsJsonl,
    catalogJsonl,
    linksJsonl,
    linkMatchesJsonl,
    pressCardsJsonl,
    playerFactsJsonl,
  };
};

/** The same bundle with these topics listed in its manifest (07 §5.9); tag the lines with `topics: [slug]`. */
export const withTopics = (files: ReturnType<typeof bundle>, slugs: readonly string[]) => ({
  ...files,
  manifestJson: JSON.stringify({
    ...(JSON.parse(files.manifestJson) as object),
    topics: slugs.map((slug) => ({ slug, names: { en: `Topic ${slug}`, ar: `موضوع ${slug}` } })),
  }),
});

/** Three clubs × three countries; every cell has one player, the top-left cell two. */
export const gridFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string) => ({
    externalRef: `test:grid-${name}-${id}`,
    kind,
    names: { en: `${name} ${id}`, ar: `${name} ${id}` },
    aliases: { en: [], ar: [] },
    popularity: 1,
    search: [`${name} ${id}`],
  });
  const clubs = ['club-a', 'club-b', 'club-c'].map((name) => entity(name, 'CLUB'));
  const countries = ['land-a', 'land-b', 'land-c'].map((name) => entity(name, 'COUNTRY'));
  const players = Array.from({ length: 10 }, (_, index) => entity(`player-${String(index)}`, 'PLAYER'));
  const line = (key: string) => ({
    ...common(key),
    gameType: 'GRID',
    content: {
      rows: clubs.map((club) => ({ kind: 'CLUB', entity: club.externalRef })),
      cols: countries.map((country) => ({ kind: 'NATIONALITY', entity: country.externalRef })),
    },
    answers: Array.from({ length: 9 }, (_, slot) => ({
      slot,
      entities: slot === 0 ? [players[0], players[9]].map((p) => p?.externalRef) : [players[slot]?.externalRef],
    })),
  });
  return { entities: [...clubs, ...countries, ...players], line, players };
};

/** A MINES category (08 §10.4): one club, one country and eight players who fit both. */
export const minesFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string) => ({
    externalRef: `test:mines-${name}-${id}`,
    kind,
    names: { en: `${name} ${id}`, ar: `${name} ${id}` },
    aliases: { en: [], ar: [] },
    popularity: 1,
    search: [`${name} ${id}`],
  });
  const club = entity('club', 'CLUB');
  const country = entity('land', 'COUNTRY');
  const players = Array.from({ length: 8 }, (_, index) => entity(`miner-${String(index)}`, 'PLAYER'));
  const line = (key: string) => ({
    ...common(key),
    gameType: 'MINES',
    content: {
      criteria: [
        { kind: 'CLUB', entity: club.externalRef },
        { kind: 'NATIONALITY', entity: country.externalRef },
      ],
    },
    answers: [{ slot: 0, entities: players.map((player) => player.externalRef) }],
  });
  return { entities: [club, country, ...players], line, players };
};

/** AUCTION lots (08 §11.4): each round offers lists of 4, 5 and 3 players, titled in both languages. */
export const auctionFixture = () => {
  const id = randomUUID().slice(0, 8);
  const sizes = [4, 5, 3];
  const players = sizes.map((size, list) =>
    Array.from({ length: size }, (_, index) => ({
      externalRef: `test:auction-${String(list)}-${String(index)}-${id}`,
      kind: 'PLAYER',
      names: {
        en: `bidder ${String(list)} ${String(index)} ${id}`,
        ar: `bidder ${String(list)} ${String(index)} ${id}`,
      },
      aliases: { en: [], ar: [] },
      popularity: 1,
      search: [`bidder ${String(list)} ${String(index)} ${id}`],
    })),
  );
  const line = (key: string) => ({
    ...common(key),
    gameType: 'AUCTION',
    content: {
      lists: sizes.map((_, list) => ({
        kind: 'SCORERS',
        title: { en: `List ${String(list)} ${id}`, ar: `List ${String(list)} ${id}` },
      })),
    },
    answers: players.map((names, slot) => ({ slot, entities: names.map((player) => player.externalRef) })),
  });
  return { entities: players.flat(), line, players };
};

/** A VAULT round: one question per numeric answer in `answers` (08 §12.4). */
export const vaultLine = (key: string, answers: readonly number[] = [11, 6, 23, 3]) => ({
  ...common(key),
  gameType: 'VAULT',
  content: {
    questions: answers.map((answerNumber, position) => ({
      template: 'TEAM_GOALS',
      text: { en: `Vault question ${String(position + 1)}?`, ar: `سؤال الخزنة ${String(position + 1)}؟` },
      answerNumber,
    })),
  },
});

/**
 * A LINEUP round: 11 starters in a 4-3-3 (slot 0 the goalkeeper, slot 5 the captain), shown names: starters 1 and 2
 * and the fake, a bench player.
 */
export const lineupFixture = () => {
  const id = randomUUID().slice(0, 8);
  const player = (label: string, name: { en: string; ar: string }) => ({
    externalRef: `test:lineup-${label}-${id}`,
    kind: 'PLAYER',
    names: { en: `${name.en} ${id}`, ar: `${name.ar} ${id}` },
    aliases: { en: [], ar: [] },
    popularity: 1,
    search: [`${name.en} ${id}`, `${name.ar} ${id}`],
  });
  const starters = [
    'Kepa', 'Lopez', 'Moreno', 'Navas', 'Ortiz', 'Pedro', 'Quintero', 'Ramos', 'Silva', 'Torres', 'Urrutia',
  ].map((name, index) => player(`s${String(index)}`, { en: name, ar: `لاعب${String(index)}` })); // prettier-ignore
  const fake = player('fake', { en: 'Benchman', ar: 'البديل' });
  const lines = ['GK', 'DEF', 'DEF', 'DEF', 'DEF', 'MID', 'MID', 'MID', 'FWD', 'FWD', 'FWD'];
  const line = (key: string) => ({
    ...common(key),
    gameType: 'LINEUP',
    content: {
      title: { en: `Team ${id} against Rivals, final`, ar: `فريق ${id} أمام المنافس، النهائي` },
      matchLine: { en: 'final (1–0)', ar: 'النهائي (1–0)' },
      team: { names: { en: `Team ${id}`, ar: `فريق ${id}` }, logoUrl: 'https://upload.wikimedia.org/team.png' },
      opponent: { names: { en: 'Rivals', ar: 'المنافس' }, logoUrl: null },
      slots: starters.map((starter, index) => ({
        line: lines[index],
        role: null,
        shirtNumber: index + 1,
        captain: index === 5,
        player: starter.externalRef,
      })),
      shown: [starters[1]?.externalRef, fake.externalRef, starters[2]?.externalRef],
      fake: fake.externalRef,
    },
    answers: [
      { slot: 0, entities: starters.map((starter) => starter.externalRef) },
      { slot: 1, entities: [fake.externalRef] },
    ],
  });
  return { entities: [...starters, fake], starters, fake, line };
};

/** A 3×3 HEX board, every cell م / m, one question per cell: two right names and one with another letter. */
export const hexFixture = () => {
  const id = randomUUID().slice(0, 8);
  const player = (cell: number, name: { en: string; ar: string }) => ({
    externalRef: `test:hex-${String(cell)}-${name.en.split(' ')[0] ?? ''}-${id}`,
    kind: 'PLAYER',
    names: name,
    aliases: { en: [], ar: [] },
    popularity: 1,
    search: [name.en, name.ar],
  });
  const lists = Array.from({ length: 9 }, (_, cell) => [
    player(cell, { en: `Mido ${String(cell)} ${id}`, ar: `ميدو ${String(cell)} ${id}` }),
    player(cell, { en: `Miro ${String(cell)} ${id}`, ar: `ميرو ${String(cell)} ${id}` }),
    player(cell, { en: `Zico ${String(cell)} ${id}`, ar: `زيكو ${String(cell)} ${id}` }),
  ]);
  const line = (key: string) => ({
    ...common(key),
    gameType: 'HEX',
    content: {
      size: 3,
      cells: lists.map((_, cell) => ({
        letter: { en: 'M', ar: 'م' },
        questions: [
          { kind: 'SCORERS', title: { en: `List ${String(cell)} ${id}`, ar: `قائمة ${String(cell)} ${id}` } },
        ],
      })),
    },
    answers: lists.map((names, slot) => ({ slot, entities: names.map((entry) => entry.externalRef) })),
  });
  return { entities: lists.flat(), line, lists };
};

/**
 * A small ONE_TWO graph around one seed player (08 §15.4): the seed faced 3 players in a final, scored in the
 * same match as 3, faced 4 in knockouts and scored against the club, so its first offer is full.
 */
export const oneTwoFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind = 'PLAYER') => ({
    externalRef: `test:onetwo-${name}-${id}`,
    kind,
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity: 50,
    search: [`${name}${id}`],
  });
  const seed = entity('seed');
  const [first, second, third, fourth] = ['alpha', 'bravo', 'charlie', 'delta'].map((name) => entity(name));
  const club = entity('club', 'CLUB');
  const final = `test:final-${id}`;
  const link = (from: { externalRef: string }, type: string, to: { externalRef: string }) => ({
    from: from.externalRef,
    type,
    to: to.externalRef,
    match: final,
  });
  const links = [
    ...[first, second, third].map((player) => link(seed, 'FACED_IN_FINAL', player)),
    ...[first, second, fourth].map((player) => link(seed, 'SCORED_IN_SAME_MATCH', player)),
    ...[first, second, third, fourth].map((player) => link(seed, 'FACED_IN_KNOCKOUT', player)),
    ...[seed, first, second, third].map((player) => link(player, 'SCORED_AGAINST', club)),
    link(fourth, 'ASSISTED', seed),
  ];
  const matches = [{ key: final, evidence: { en: `Final ${id}`, ar: `نهائي ${id}` } }];
  const line = (key: string) => ({
    ...common(key),
    gameType: 'ONE_TWO',
    content: { seed: seed.externalRef },
    answers: [],
  });
  return {
    entities: [seed, first, second, third, fourth, club],
    seed,
    first,
    second,
    third,
    fourth,
    club,
    links,
    matches,
    line,
  };
};

/**
 * A 3 × 3 BRIDGE board (08 §16.4) whose clubs all conceded to the same 14 scorers, so every line has every scorer;
 * the outsider is a catalog player who scored against one club only: a known name that is wrong on every line.
 */
export const bridgeFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind = 'PLAYER') => ({
    externalRef: `test:bridge-${name}-${id}`,
    kind,
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity: 50,
    search: [`${name}${id}`],
  });
  const clubs = Array.from({ length: 9 }, (_, index) => entity(`club${String(index)}`, 'CLUB'));
  const scorers = Array.from({ length: 14 }, (_, index) => entity(`scorer${String(index)}`));
  const outsider = entity('outsider');
  const match = `test:bridge-match-${id}`;
  const scored = (player: { externalRef: string }, club: { externalRef: string }) => ({
    from: player.externalRef,
    type: 'SCORED_AGAINST',
    to: club.externalRef,
    match,
  });
  const links = [...scorers.flatMap((player) => clubs.map((club) => scored(player, club))), scored(outsider, clubs[0])];
  const matches = [{ key: match, evidence: { en: `Goal ${id}`, ar: `هدف ${id}` } }];
  /** `order` reorders the clubs, so a second board of the same clubs is different content. */
  const line = (key: string, order: 'AS_IS' | 'REVERSED' = 'AS_IS') => ({
    ...common(key),
    gameType: 'BRIDGE',
    content: {
      size: 3,
      clubs: (order === 'AS_IS' ? clubs : [...clubs].reverse()).map((club) => club.externalRef),
    },
    answers: [],
  });
  return { entities: [...clubs, ...scorers, outsider], clubs, scorers, outsider, links, matches, line };
};

/**
 * IMPOSTER rounds (08 §18.5): a secret player, and a second player whose name a clue may not use either. Each has
 * a distinctive name word, so a clue with that one word is refused too.
 */
export const imposterFixture = () => {
  const id = randomUUID().slice(0, 8);
  const player = (name: string) => ({
    externalRef: `test:imposter-${name}-${id}`,
    kind: 'PLAYER',
    names: { en: `${name} Star${id}`, ar: `${name} نجم${id}` },
    aliases: { en: [], ar: [] },
    popularity: 90,
    search: [`${name.toLowerCase()} star${id}`],
    nameWords: [{ form: `star${id}`, sharedBy: 1 }],
  });
  const secret = player('Secret');
  const other = player('Other');
  // Both share the word star…: give the other its own distinctive word.
  other.nameWords = [{ form: `other${id}`, sharedBy: 1 }];
  const line = (key: string) => ({
    ...common(key),
    gameType: 'IMPOSTER',
    content: { secret: secret.externalRef },
    answers: [{ slot: 0, entities: [secret.externalRef] }],
  });
  return { entities: [secret, other], secret, other, otherWord: `Other${id}`, line };
};

/**
 * THREAD rounds (08 §17.4) over five entities of three kinds: a club, the club it beat, a captain, the player who
 * set up a goal, a country. `variant` changes the texts, so several threads of the same answers are different content.
 */
export const threadFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string) => ({
    externalRef: `test:thread-${name}-${id}`,
    kind,
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity: 50,
    search: [`${name}${id}`],
  });
  const answers = [
    entity('winner', 'CLUB'),
    entity('beaten', 'CLUB'),
    entity('captain', 'PLAYER'),
    entity('provider', 'PLAYER'),
    entity('homeland', 'COUNTRY'),
  ];
  const hops = ['FINAL_WINNER', 'FINAL_OPPONENT', 'CAPTAIN', 'ASSIST', 'NATIONALITY'];
  const line = (key: string, variant = 1) => ({
    ...common(key),
    gameType: 'THREAD',
    content: {
      rooms: answers.map((answer, room) => ({
        hop: hops[room],
        answerKind: answer.kind,
        text: {
          en: `Thread ${String(variant)} room ${String(room)}?`,
          ar: `خيط ${String(variant)} غرفة ${String(room)}؟`,
        },
        jumpText:
          room === answers.length - 1
            ? null
            : {
                en: `Thread ${String(variant)} jump ${String(room)}?`,
                ar: `خيط ${String(variant)} قفزة ${String(room)}؟`,
              },
      })),
    },
    answers: answers.map((answer, slot) => ({ slot, entities: [answer.externalRef] })),
  });
  return { entities: answers, answers, line };
};

/**
 * HIGH_PRESS cards and facts (08 §20.5): six players fit the base club; a league, an honour and an era split them.
 * `outsider` is a known player who does not fit the club; `unknown` is not eligible but fits everything.
 */
export const highPressFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, popularity: number) => ({
    externalRef: `test:press-${name}-${id}`,
    kind: 'PLAYER',
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity,
    search: [`${name}${id}`],
  });
  const players = Array.from({ length: 6 }, (_, index) => entity(`presser${String(index)}`, 100 - index));
  const outsider = entity('pressoutsider', 90);
  const unknown = entity('pressunknown', 1);
  const card = (cardId: string, group: string, en: string) => ({
    cardId,
    group,
    parentCardId: null,
    labels: { en, ar: en },
    entityRef: null,
  });
  const base = card(`club:test-${id}`, 'CLUB', `Played for Club ${id}`);
  const league = card(`league:test-${id}`, 'LEAGUE', `Played in League ${id}`);
  const honour = card(`honour:test-${id}`, 'HONOUR', `Won Cup ${id}`);
  const era = card('era:1985-1990', 'ERA', 'Born 1985–1990');
  const fitsOf: Record<string, number[]> = {
    [base.cardId]: [0, 1, 2, 3, 4, 5],
    [league.cardId]: [0, 1, 2],
    [honour.cardId]: [0, 1, 3],
    [era.cardId]: [0, 3, 5],
  };
  const fact = (player: { externalRef: string }, eligible: boolean, cardIds: string[]) => ({
    externalRef: player.externalRef,
    eligible,
    cards: cardIds,
    evidence: Object.fromEntries(cardIds.map((cardId) => [cardId, { en: `proof ${cardId}`, ar: `دليل ${cardId}` }])),
  });
  const facts = [
    ...players.map((player, index) =>
      fact(
        player,
        true,
        Object.keys(fitsOf).filter((cardId) => fitsOf[cardId]?.includes(index)),
      ),
    ),
    fact(outsider, true, [league.cardId]),
    fact(unknown, false, [base.cardId, league.cardId, honour.cardId, era.cardId]),
  ];
  /** The best-known eligible player who fits every one of `cardIds`, not one of `burned`. */
  const fittingPlayer = (cardIds: readonly string[], burned: readonly string[] = []) =>
    players.find(
      (player, index) =>
        !burned.includes(player.names.en) && cardIds.every((cardId) => fitsOf[cardId]?.includes(index)),
    );
  const line = (key: string) => ({
    ...common(key),
    gameType: 'HIGH_PRESS',
    content: { baseCardId: base.cardId },
    answers: [],
  });
  return {
    entities: [...players, outsider, unknown],
    players,
    outsider,
    unknown,
    cards: [base, league, honour, era],
    facts,
    base,
    fittingPlayer,
    line,
  };
};

/**
 * RADAR profiles (08 §22.4) on the HIGH_PRESS facts: four players get a profile, three of them complete (the third
 * has a null Champions League count), and a country entity is the nation. The other players have no profile.
 */
export const radarFixture = () => {
  const press = highPressFixture();
  const id = randomUUID().slice(0, 8);
  const country = {
    externalRef: `test:radar-country-${id}`,
    kind: 'COUNTRY',
    names: { en: `Land${id}`, ar: `بلد${id}` },
    aliases: { en: [], ar: [] },
    popularity: 50,
    search: [`land${id}`],
  };
  const profile = (bornYear: number, uclTitles: number | null) => ({
    nation: country.externalRef,
    continent: 'africa',
    line: 'FWD',
    bornYear,
    uclTitles,
    worldCupStatus: 'PLAYED',
    ballonDor: 0,
    topics: ['test-topic'],
  });
  const profiles = [profile(1987, 4), profile(1990, 1), profile(1985, null), profile(1992, 0)];
  const facts = press.facts.map((fact, index) => {
    const playerProfile = index < profiles.length ? profiles[index] : undefined;
    return playerProfile ? { ...fact, profile: playerProfile } : fact;
  });
  const line = (key: string, topic: string | null = null) => ({
    ...common(key),
    gameType: 'RADAR',
    content: { pool: { topic } },
    answers: [],
  });
  return { ...press, entities: [...press.entities, country], country, facts, line };
};

/**
 * RADAR for the battle e2e (08 §22): twelve eligible players with complete profiles, two countries, and one known
 * player whose Champions League count is null, so a guess at him is `NOT_IN_RECORDS`.
 */
export const radarBattleFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string, popularity: number) => ({
    externalRef: `test:radar-${name}-${id}`,
    kind,
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity,
    search: [`${name}${id}`],
  });
  const countries = [entity('landa', 'COUNTRY', 50), entity('landb', 'COUNTRY', 49)];
  const players = Array.from({ length: 12 }, (_, index) => entity(`radarer${String(index)}`, 'PLAYER', 100 - index));
  const incomplete = entity('radarincomplete', 'PLAYER', 60);
  const card = {
    cardId: `pos:radar-${id}`,
    group: 'POSITION',
    parentCardId: null,
    labels: { en: 'Radar', ar: 'رادار' },
    entityRef: null,
  };
  const profileOf = (index: number, uclTitles: number | null) => ({
    nation: (countries[index % 2] as { externalRef: string }).externalRef,
    continent: index % 2 === 0 ? 'europe' : 'africa',
    line: (['GK', 'DEF', 'MID', 'FWD'] as const)[index % 4],
    bornYear: 1980 + index,
    uclTitles,
    worldCupStatus: (['NEVER', 'PLAYED', 'CHAMPION'] as const)[index % 3],
    ballonDor: index === 0 ? 1 : 0,
    topics: [],
  });
  const fact = (player: { externalRef: string }, eligible: boolean, profile: object) => ({
    externalRef: player.externalRef,
    eligible,
    cards: [card.cardId],
    evidence: { [card.cardId]: { en: 'Radar', ar: 'رادار' } },
    profile,
  });
  const facts = [
    ...players.map((player, index) => fact(player, true, profileOf(index, index % 4))),
    fact(incomplete, false, profileOf(5, null)),
  ];
  const line = (key: string) => ({
    ...common(key),
    gameType: 'RADAR',
    content: { pool: { topic: null } },
    answers: [],
  });
  return { entities: [...countries, ...players, incomplete], players, incomplete, cards: [card], facts, line };
};

/**
 * EXCLUSIVE lists (08 §23.4): three lists of 10, 9 and 8 players, the same content shape as AUCTION. `line` can be
 * called once per round, so a battle never plays a question twice.
 */
export const exclusiveFixture = () => {
  const id = randomUUID().slice(0, 8);
  const sizes = [10, 9, 8];
  const lists = sizes.map((size, list) =>
    Array.from({ length: size }, (_, index) => {
      const name = `striker${String(list)}x${String(index)}${id}`;
      return {
        externalRef: `test:exclusive-${String(list)}-${String(index)}-${id}`,
        kind: 'PLAYER',
        names: { en: name, ar: name },
        aliases: { en: [], ar: [] },
        popularity: 100 - index,
        search: [name],
      };
    }),
  );
  const line = (key: string) => ({
    ...common(key),
    gameType: 'EXCLUSIVE',
    content: {
      lists: sizes.map((_, list) => ({
        kind: 'SCORERS',
        title: { en: `Exclusive list ${String(list)} ${id}`, ar: `قايمة ${String(list)} ${id}` },
      })),
    },
    answers: lists.map((players, slot) => ({ slot, entities: players.map((player) => player.externalRef) })),
  });
  return { entities: lists.flat(), lists, line };
};

/**
 * WHO_HOLDS fixture (08 §24): 12 eligible players with complete radar profiles and press cards across clubs, leagues
 * and countries (plus honours from profiles), 1 obscure player (eligible: false), 1 incomplete player (null UCL),
 * and a RADAR pool line. Every eligible player fits at least one pair of different-kind conditions.
 */
export const whoHoldsFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string, popularity: number) => ({
    externalRef: `test:whoholds-${name}-${id}`,
    kind,
    names: { en: `${name}${id}`, ar: `${name}${id}` },
    aliases: { en: [], ar: [] },
    popularity,
    search: [`${name}${id}`],
  });
  const countryA = entity('countrya', 'COUNTRY', 60);
  const countryB = entity('countryb', 'COUNTRY', 59);
  const players = Array.from({ length: 12 }, (_, index) => entity(`holder${String(index)}`, 'PLAYER', 100 - index));
  const obscure = entity('obscure', 'PLAYER', 10);
  const incomplete = entity('incomplete', 'PLAYER', 80);

  const card = (cardId: string, group: string, label: string) => ({
    cardId,
    group,
    parentCardId: null,
    labels: { en: label, ar: label },
    entityRef: null,
  });
  const clubA = card(`club:wh-a-${id}`, 'CLUB', `ClubA ${id}`);
  const clubB = card(`club:wh-b-${id}`, 'CLUB', `ClubB ${id}`);
  const leagueA = card(`league:wh-la-${id}`, 'LEAGUE', `LeagueA ${id}`);
  const leagueB = card(`league:wh-lb-${id}`, 'LEAGUE', `LeagueB ${id}`);
  const cards = [clubA, clubB, leagueA, leagueB];

  const profileOf = (index: number, uclTitles: number | null) => ({
    nation: index % 2 === 0 ? countryA.externalRef : countryB.externalRef,
    continent: index % 2 === 0 ? 'europe' : 'south-america',
    line: (['GK', 'DEF', 'MID', 'FWD'] as const)[index % 4],
    bornYear: 1970 + index * 2,
    uclTitles,
    worldCupStatus: (['CHAMPION', 'PLAYED', 'NEVER'] as const)[index % 3],
    ballonDor: index < 6 ? 1 : 0,
    topics: [],
  });

  const makeFact = (
    player: { externalRef: string },
    eligible: boolean,
    cardIds: string[],
    profile: ReturnType<typeof profileOf>,
  ) => ({
    externalRef: player.externalRef,
    eligible,
    cards: cardIds,
    evidence: Object.fromEntries(cardIds.map((cardId) => [cardId, { en: 'ok', ar: 'ok' }])),
    profile,
  });

  const facts = [
    ...players.map((player, index) =>
      makeFact(
        player,
        true,
        [index < 6 ? clubA.cardId : clubB.cardId, index % 2 === 0 ? leagueA.cardId : leagueB.cardId],
        profileOf(index, index % 3 === 0 ? 2 : 1),
      ),
    ),
    makeFact(obscure, false, [clubA.cardId, leagueA.cardId], profileOf(13, 1)),
    makeFact(incomplete, true, [clubA.cardId, leagueA.cardId], profileOf(14, null)),
  ];

  const line = (key: string) => ({
    ...common(key),
    gameType: 'RADAR',
    content: { pool: { topic: null } },
    answers: [],
  });

  return {
    entities: [countryA, countryB, ...players, obscure, incomplete],
    players,
    obscure,
    incomplete,
    cards,
    facts,
    clubA,
    clubB,
    leagueA,
    leagueB,
    line,
  };
};

/** Two FORGED cards (08 §26.6) of made-up teams: 11 starters a side (captain at 0), two bench players, two goals. */
export const forgedFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (label: string, kind: string) => ({
    externalRef: `test:forged-${label}-${id}`,
    kind,
    names: { en: `${label} ${id}`, ar: `${label} ${id}` },
    aliases: { en: [], ar: [] },
    popularity: 1,
    search: [`${label.toLowerCase()} ${id}`],
  });
  const side = (card: number, team: string) => ({
    club: entity(`club${String(card)}${team}`, 'CLUB'),
    starters: Array.from({ length: 4 }, (_, index) => entity(`p${String(card)}${team}${String(index)}`, 'PLAYER')),
    otherStarters: [entity(`o${String(card)}${team}0`, 'PLAYER')],
    bench: [entity(`b${String(card)}${team}0`, 'PLAYER'), entity(`b${String(card)}${team}1`, 'PLAYER')],
  });
  const cards = [0, 1].map((card) => ({ home: side(card, 'h'), away: side(card, 'a') }));
  const lines = ['GK', 'DEF', 'MID', 'FWD'];
  const cardContent = (card: (typeof cards)[number], index: number) => ({
    title: { en: `Final ${String(index)} ${id}`, ar: `نهائي ${String(index)} ${id}` },
    date: '2019-06-01',
    home: card.home.club.externalRef,
    away: card.away.club.externalRef,
    score: { home: 0, away: 2, extraTime: false, shootout: null },
    goals: [
      {
        minute: 2,
        team: 'AWAY',
        scorer: card.away.starters[3]?.externalRef,
        assist: null,
        penalty: true,
        ownGoal: false,
      },
      {
        minute: 87,
        team: 'AWAY',
        scorer: card.away.bench[0]?.externalRef,
        assist: card.away.starters[1]?.externalRef,
        penalty: false,
        ownGoal: false,
      },
    ],
    lineups: Object.fromEntries(
      (['home', 'away'] as const).map((key) => [
        key,
        {
          starters: card[key].starters.map((starter, n) => ({
            player: starter.externalRef,
            shirtNumber: n + 1,
            line: lines[n],
            captain: n === 0,
          })),
          otherStarters: card[key].otherStarters.map((player) => player.externalRef),
          bench: card[key].bench.map((player) => player.externalRef),
        },
      ]),
    ),
  });
  const refs = (players: { externalRef: string }[]) => players.map((player) => player.externalRef);
  const answers = cards.flatMap((card, index) => [
    { slot: index * 6, entities: refs([...card.home.starters, ...card.home.otherStarters, ...card.home.bench]) },
    { slot: index * 6 + 1, entities: refs([...card.away.starters, ...card.away.otherStarters, ...card.away.bench]) },
    { slot: index * 6 + 2, entities: refs(card.home.bench) },
    { slot: index * 6 + 3, entities: refs(card.away.bench) },
    { slot: index * 6 + 4, entities: refs(card.home.starters) },
    { slot: index * 6 + 5, entities: refs(card.away.starters) },
  ]);
  const line = (key: string) => ({
    ...common(key),
    gameType: 'FORGED',
    content: { cards: cards.map(cardContent) },
    answers,
  });
  const entities = cards.flatMap((card) =>
    (['home', 'away'] as const).flatMap((key) => [
      card[key].club,
      ...card[key].starters,
      ...card[key].otherStarters,
      ...card[key].bench,
    ]),
  );
  return { entities, cards, line };
};
/** A 3×3 SIEGE board with 9 distinct (club, kind) cells and 10 players (every cell accepts all 10, plus 1 decoy). */
export const siegeFixture = () => {
  const id = randomUUID().slice(0, 8);
  const entity = (name: string, kind: string, popularity: number) => ({
    externalRef: `test:siege-${name}-${id}`,
    kind,
    names: { en: `${name} ${id}`, ar: `${name} ${id}` },
    aliases: { en: [], ar: [] },
    popularity,
    search: [`${name.toLowerCase()} ${id}`],
    nameWords: [{ form: `${name.toLowerCase()}${id}`, sharedBy: 1 }],
  });
  const kinds = ['LEAGUE_GOALS', 'BALLON_DOR', 'UCL_WINNER', 'WORLD_CUP_WINNER'] as const;
  const clubs = Array.from({ length: 9 }, (_, index) => entity(`club${String(index)}`, 'CLUB', 50 + index));
  const players = Array.from({ length: 10 }, (_, index) => entity(`striker${String(index)}`, 'PLAYER', 100 - index));
  const decoy = entity('decoy', 'PLAYER', 20);
  const cells = clubs.map((club, index) => {
    const kind = kinds[index % kinds.length];
    return {
      club: { id: club.externalRef, name: club.names },
      kind,
      title: { en: `Cell ${String(index)} (${kind})`, ar: `خانة ${String(index)} (${kind})` },
      ...(kind === 'LEAGUE_GOALS' ? { threshold: 100 } : {}),
    };
  });
  const line = (key: string) => ({
    ...common(key),
    gameType: 'SIEGE',
    content: { size: 3, cells },
    answers: Array.from({ length: 9 }, (_, slot) => ({
      slot,
      entities: players.map((player) => player.externalRef),
    })),
  });
  return {
    entities: [...clubs, ...players, decoy],
    clubs,
    players,
    decoy,
    line,
  };
};
