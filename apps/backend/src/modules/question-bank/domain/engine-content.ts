import type { Locale } from '@shared/kernel';
import type {
  AnswerKind,
  EntityKind,
  ForgedCardContent,
  ForgedSide,
  GameBody,
  GameType,
  GridCriterion,
  LineupLine,
  LocalizedText,
  MinesCriterion,
  SiegeCellKind,
} from './question-content';

export interface EngineGridCriterion {
  kind: GridCriterion['kind'];
  entityId: string;
}

export type EngineMinesCriterion =
  { kind: 'CLUB' | 'NATIONALITY'; entityId: string } | { kind: 'DECADE'; fromYear: number };

/** One side of a FORGED card with entity ids (08 §26.2): 4 shown starters, unshown starters, and bench. */
export interface EngineForgedLineup {
  starters: { playerEntityId: string; shirtNumber: number | null; line: LineupLine; captain: boolean }[];
  otherStarterEntityIds: string[];
  benchEntityIds: string[];
  /** Each bench player's line, in `benchEntityIds` order; null when the source has none. */
  benchLines: (LineupLine | null)[];
  /** Each bench player's short role (CB, LW, ...), in `benchEntityIds` order; null when unknown. */
  benchRoles: (string | null)[];
}

/** A FORGED card as the engine reads it (08 §26.2). */
export interface EngineForgedCard {
  title: LocalizedText;
  date: string | null;
  homeEntityId: string;
  awayEntityId: string;
  homeLogoUrl: string | null;
  awayLogoUrl: string | null;
  score: { home: number; away: number; extraTime: boolean; shootout: { home: number; away: number } | null };
  goals: {
    minute: number;
    team: ForgedSide;
    scorerEntityId: string;
    assistEntityId: string | null;
    penalty: boolean;
    ownGoal: boolean;
  }[];
  lineups: Record<'home' | 'away', EngineForgedLineup>;
}

/** A round's game-specific part as the engine reads it: catalog references are entity ids (08 §5.4). */
export type EngineGameBody =
  | {
      gameType: 'BUZZER';
      answerKind: AnswerKind;
      steps: Partial<Record<Locale, string[]>>;
      explanation: LocalizedText | null;
      answerNumber: number | null;
    }
  | {
      gameType: 'CAREER';
      playerEntityId: string;
      spells: { clubEntityId: string; fromYear: number; toYear: number | null; loan: boolean }[];
    }
  | { gameType: 'WHO_IS_PLAYER'; playerEntityId: string; clues: { kind: string; text: LocalizedText }[] }
  | { gameType: 'GRID'; rows: EngineGridCriterion[]; cols: EngineGridCriterion[] }
  | { gameType: 'MINES'; criteria: EngineMinesCriterion[] }
  | { gameType: 'AUCTION'; lists: { kind: string; title: LocalizedText }[] }
  | { gameType: 'EXCLUSIVE'; lists: { kind: string; title: LocalizedText }[] }
  | { gameType: 'VAULT'; questions: { template: string; text: LocalizedText; answerNumber: number }[] }
  | {
      gameType: 'HEX';
      size: number;
      cells: { letter: LocalizedText; questions: { kind: string; title: LocalizedText }[] }[];
    }
  | {
      gameType: 'LINEUP';
      title: LocalizedText;
      matchLine: LocalizedText | null;
      /** Names in the battle's languages and the logo URL; null when the bundle had no teams (08 §14.4). */
      team: { names: LocalizedText; logoUrl: string | null } | null;
      opponent: { names: LocalizedText; logoUrl: string | null } | null;
      slots: {
        line: LineupLine;
        role: string | null;
        shirtNumber: number | null;
        captain: boolean;
        playerEntityId: string;
      }[];
      shownEntityIds: string[];
      fakeEntityId: string;
    }
  | { gameType: 'ONE_TWO'; seedEntityId: string }
  | { gameType: 'BRIDGE'; size: number; clubEntityIds: string[] }
  | { gameType: 'IMPOSTER'; secretEntityId: string }
  | { gameType: 'HIGH_PRESS'; baseCardId: string }
  | { gameType: 'RADAR'; poolTopic: string | null }
  | { gameType: 'FORGED'; cards: EngineForgedCard[] }
  | {
      gameType: 'THREAD';
      rooms: { hop: string; answerKind: EntityKind; text: LocalizedText; jumpText: LocalizedText | null }[];
    }
  | {
      gameType: 'SIEGE';
      size: number;
      cells: {
        clubEntityId: string;
        clubName: LocalizedText;
        kind: SiegeCellKind;
        title: LocalizedText;
        threshold: number | null;
      }[];
    };

/** Everything the engine needs to play one round. Server side only: never sent to a client as is. */
export interface EngineContent {
  contentId: string;
  gameType: GameType;
  answerKind: AnswerKind;
  difficulty: number;
  body: EngineGameBody;
  /** Accepted answers per slot, for the reveal at the end of a round. Correctness goes through AnswerChecker. */
  acceptedAnswers: { slot: number; entityIds: string[] }[];
}

/** Every catalog reference a body points at, so they can be looked up in one query. */
export function listEntityReferencesOfBody(body: GameBody): string[] {
  switch (body.gameType) {
    case 'BUZZER':
    case 'AUCTION':
    case 'EXCLUSIVE':
    case 'VAULT':
    case 'HEX':
      return [];
    case 'CAREER':
      return [body.player, ...body.spells.map((spell) => spell.club)];
    case 'WHO_IS_PLAYER':
      return [body.player];
    case 'GRID':
      return [...body.rows, ...body.cols].map((criterion) => criterion.entity);
    case 'MINES':
      return body.criteria.flatMap((criterion) => ('entity' in criterion ? [criterion.entity] : []));
    case 'LINEUP':
      return [...body.slots.map((slot) => slot.player), body.fake];
    case 'ONE_TWO':
      return [body.seed];
    case 'BRIDGE':
      return body.clubs;
    case 'THREAD':
    case 'HIGH_PRESS':
    case 'RADAR':
      return [];
    case 'IMPOSTER':
      return [body.secret];
    case 'FORGED':
      return body.cards.flatMap((card) => [
        card.home,
        card.away,
        ...(['home', 'away'] as const).flatMap((side) => [
          ...card.lineups[side].starters.map((starter) => starter.player),
          ...(card.lineups[side].otherStarters ?? []),
          ...card.lineups[side].bench,
        ]),
        ...card.goals.flatMap((goal) => (goal.assist ? [goal.scorer, goal.assist] : [goal.scorer])),
      ]);
    case 'SIEGE':
      return body.cells.map((cell) => cell.club.id);
  }
}

const keepLocales = <T>(
  byLocale: Partial<Record<Locale, T>>,
  locales: readonly Locale[],
): Partial<Record<Locale, T>> => {
  const kept: Partial<Record<Locale, T>> = {};
  for (const locale of locales) {
    const value = byLocale[locale];
    if (value === undefined) throw new Error(`The content has no text in locale ${locale}`);
    kept[locale] = value;
  }
  return kept;
};

/**
 * Builds the engine's view of a stored body: references become entity ids and texts are kept only in
 * the battle's locales. A missing reference or locale is a broken invariant (import and selection check both).
 */
export function toEngineBody(
  body: GameBody,
  entityIdOfReference: (externalRef: string) => string | undefined,
  locales: readonly Locale[],
): EngineGameBody {
  const idOf = (externalRef: string): string => {
    const id = entityIdOfReference(externalRef);
    if (id === undefined) throw new Error(`The content points at ${externalRef}, which is not in the catalog`);
    return id;
  };
  switch (body.gameType) {
    case 'BUZZER':
      return {
        gameType: 'BUZZER',
        answerKind: body.answerKind,
        steps: keepLocales(body.steps, locales),
        explanation: body.explanation === null ? null : pickAvailableLocales(body.explanation, locales),
        answerNumber: body.answerNumber,
      };
    case 'CAREER':
      return {
        gameType: 'CAREER',
        playerEntityId: idOf(body.player),
        spells: body.spells.map(({ club, ...spell }) => ({ clubEntityId: idOf(club), ...spell })),
      };
    case 'WHO_IS_PLAYER':
      return {
        gameType: 'WHO_IS_PLAYER',
        playerEntityId: idOf(body.player),
        clues: body.clues.map((clue) => ({ kind: clue.kind, text: keepLocales(clue.text, locales) })),
      };
    case 'GRID': {
      const criterionOf = (criterion: GridCriterion): EngineGridCriterion => ({
        kind: criterion.kind,
        entityId: idOf(criterion.entity),
      });
      return { gameType: 'GRID', rows: body.rows.map(criterionOf), cols: body.cols.map(criterionOf) };
    }
    case 'AUCTION':
    case 'EXCLUSIVE':
      return {
        gameType: body.gameType,
        lists: body.lists.map((list) => ({ kind: list.kind, title: keepLocales(list.title, locales) })),
      };
    case 'HEX':
      return {
        gameType: 'HEX',
        size: body.size,
        cells: body.cells.map((cell) => ({
          letter: keepLocales(cell.letter, locales),
          questions: cell.questions.map((question) => ({
            kind: question.kind,
            title: keepLocales(question.title, locales),
          })),
        })),
      };
    case 'LINEUP':
      return {
        gameType: 'LINEUP',
        title: keepLocales(body.title, locales),
        matchLine: body.matchLine ? keepLocales(body.matchLine, locales) : null,
        team: body.team ? { names: keepLocales(body.team.names, locales), logoUrl: body.team.logoUrl } : null,
        opponent: body.opponent
          ? { names: keepLocales(body.opponent.names, locales), logoUrl: body.opponent.logoUrl }
          : null,
        slots: body.slots.map(({ player, ...slot }) => ({ ...slot, playerEntityId: idOf(player) })),
        shownEntityIds: body.shown.map(idOf),
        fakeEntityId: idOf(body.fake),
      };
    case 'ONE_TWO':
      return { gameType: 'ONE_TWO', seedEntityId: idOf(body.seed) };
    case 'BRIDGE':
      return { gameType: 'BRIDGE', size: body.size, clubEntityIds: body.clubs.map(idOf) };
    case 'IMPOSTER':
      return { gameType: 'IMPOSTER', secretEntityId: idOf(body.secret) };
    case 'HIGH_PRESS':
      return { gameType: 'HIGH_PRESS', baseCardId: body.baseCardId };
    case 'RADAR':
      return { gameType: 'RADAR', poolTopic: body.pool.topic };
    case 'FORGED':
      return { gameType: 'FORGED', cards: body.cards.map((card) => toEngineForgedCard(card, idOf, locales)) };
    case 'THREAD':
      return {
        gameType: 'THREAD',
        rooms: body.rooms.map((room) => ({
          hop: room.hop,
          answerKind: room.answerKind,
          text: keepLocales(room.text, locales),
          jumpText: room.jumpText === null ? null : keepLocales(room.jumpText, locales),
        })),
      };
    case 'VAULT':
      return {
        gameType: 'VAULT',
        questions: body.questions.map((question) => ({ ...question, text: keepLocales(question.text, locales) })),
      };
    case 'MINES': {
      const criterionOf = (criterion: MinesCriterion): EngineMinesCriterion =>
        criterion.kind === 'DECADE' ? criterion : { kind: criterion.kind, entityId: idOf(criterion.entity) };
      return { gameType: 'MINES', criteria: body.criteria.map(criterionOf) };
    }
    case 'SIEGE':
      return {
        gameType: 'SIEGE',
        size: body.size,
        cells: body.cells.map((cell) => ({
          clubEntityId: idOf(cell.club.id),
          clubName: keepLocales(cell.club.name, locales),
          kind: cell.kind,
          title: keepLocales(cell.title, locales),
          threshold: cell.threshold,
        })),
      };
  }
}

function toEngineForgedCard(
  card: ForgedCardContent,
  idOf: (externalRef: string) => string,
  locales: readonly Locale[],
): EngineForgedCard {
  const sideOf = (side: 'home' | 'away'): EngineForgedLineup => ({
    starters: card.lineups[side].starters.map(({ player, ...starter }) => ({
      ...starter,
      playerEntityId: idOf(player),
    })),
    otherStarterEntityIds: (card.lineups[side].otherStarters ?? []).map(idOf),
    benchEntityIds: card.lineups[side].bench.map(idOf),
    benchLines: card.lineups[side].benchLines ?? card.lineups[side].bench.map(() => null),
    benchRoles: card.lineups[side].benchRoles ?? card.lineups[side].bench.map(() => null),
  });
  return {
    title: keepLocales(card.title, locales),
    date: card.date,
    homeEntityId: idOf(card.home),
    awayEntityId: idOf(card.away),
    homeLogoUrl: card.homeLogoUrl ?? null,
    awayLogoUrl: card.awayLogoUrl ?? null,
    score: card.score,
    goals: card.goals.map(({ scorer, assist, ...goal }) => ({
      ...goal,
      scorerEntityId: idOf(scorer),
      assistEntityId: assist === null ? null : idOf(assist),
    })),
    lineups: { home: sideOf('home'), away: sideOf('away') },
  };
}

// An explanation is optional per locale, so a missing one is left out instead of failing.
function pickAvailableLocales(text: LocalizedText, locales: readonly Locale[]): LocalizedText {
  const kept: LocalizedText = {};
  for (const locale of locales) {
    const value = text[locale];
    if (value !== undefined) kept[locale] = value;
  }
  return kept;
}
