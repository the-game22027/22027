import { createHash } from 'node:crypto';
import { type Locale, LOCALES } from '@shared/kernel';

export const GAME_TYPES = [
  'BUZZER',
  'CAREER',
  'WHO_IS_PLAYER',
  'GRID',
  'MINES',
  'AUCTION',
  'VAULT',
  'HEX',
  'LINEUP',
  'ONE_TWO',
  'BRIDGE',
  'THREAD',
  'IMPOSTER',
  'HIGH_PRESS',
  'RADAR',
  'EXCLUSIVE',
  'WHO_HOLDS',
  'FORGED',
  'SIEGE',
] as const;
export type GameType = (typeof GAME_TYPES)[number];

/** Kinds of answer catalog entities (08 §5). */
export const ENTITY_KINDS = ['PLAYER', 'CLUB', 'NATIONAL_TEAM', 'COUNTRY', 'COMPETITION', 'COACH'] as const;
export type EntityKind = (typeof ENTITY_KINDS)[number];

/** What a typed answer must be (08 §4). `NUMBER` answers are numbers, every other kind is a catalog entity. */
export const ANSWER_KINDS = [...ENTITY_KINDS, 'NUMBER'] as const;
export type AnswerKind = (typeof ANSWER_KINDS)[number];

export interface LocalizedQuestionText {
  text: string;
  explanation: string | null;
}

export interface OptionContent {
  position: number;
  isCorrect: boolean;
  entityRef: string | null;
  locales: Partial<Record<Locale, string>>;
}

/** Legacy multiple choice (P5.1). Still importable, never served by a game (ADR-0015). */
export interface SingleChoiceContent {
  type: 'SINGLE_CHOICE';
  category: string;
  difficulty: number;
  locales: Partial<Record<Locale, LocalizedQuestionText>>;
  options: OptionContent[];
  validUntil: Date | null;
}

export type LocalizedText = Partial<Record<Locale, string>>;

export interface GridCriterion {
  kind: 'CLUB' | 'NATIONALITY' | 'COMPETITION_WON';
  entity: string;
}

/** A MINES category: a club plus a citizenship or a decade (08 §10.4). */
export type MinesCriterion = { kind: 'CLUB' | 'NATIONALITY'; entity: string } | { kind: 'DECADE'; fromYear: number };

/** One AUCTION list (08 §11.4): its kind and its title, written by the pipeline in each locale. */
export interface AuctionList {
  kind: string;
  title: LocalizedText;
}

/** One VAULT question (08 §12.4): its template, its text in each locale, and its numeric answer. */
export interface VaultQuestion {
  template: string;
  text: LocalizedText;
  answerNumber: number;
}

/** One HEX cell (08 §13.5): its letter in each locale and the lists asked behind it, in order. */
/** One room of a thread (08 §17.4): its question points at the answer of the room before it. */
export interface ThreadRoom {
  hop: string;
  /** What this room's one answer is: rooms of one thread mix clubs, players and countries. */
  answerKind: EntityKind;
  text: LocalizedText;
  /** The room and the next folded into one harder question; null in the last room. */
  jumpText: LocalizedText | null;
}

export interface HexCell {
  letter: LocalizedText;
  questions: AuctionList[];
}

export const LINEUP_LINES = ['GK', 'DEF', 'MID', 'FWD'] as const;
export type LineupLine = (typeof LINEUP_LINES)[number];

export const SIEGE_CELL_KINDS = ['UCL_WINNER', 'BALLON_DOR', 'WORLD_CUP_WINNER', 'LEAGUE_GOALS'] as const;
export type SiegeCellKind = (typeof SIEGE_CELL_KINDS)[number];

/** One cell of a SIEGE board (08 §25.4): a club plus a career condition, answered by a player. */
export interface SiegeCell {
  club: { id: string; name: LocalizedText };
  kind: SiegeCellKind;
  title: LocalizedText;
  threshold: number | null;
}

/** One slot of a LINEUP formation (08 §14.4): where it is drawn and who started there. */
export interface LineupSlot {
  line: LineupLine;
  /** A role code the app translates (`CB`, `LW`), or null when the source only knows the line. */
  role: string | null;
  shirtNumber: number | null;
  captain: boolean;
  player: string;
}

/** A team of a LINEUP round (08 §14.4): its names and its logo (a club logo or a national flag), null when none. */
export interface LineupTeam {
  names: LocalizedText;
  logoUrl: string | null;
}

export type ForgedSide = 'HOME' | 'AWAY';

/** One starter on a FORGED card (08 §26.2), in drawing order. */
export interface ForgedStarter {
  player: string;
  shirtNumber: number | null;
  line: LineupLine;
  captain: boolean;
}

/** One goal on a FORGED card: `team` is the side it counts for; an own goal's scorer is from the other side. */
export interface ForgedGoal {
  minute: number;
  team: ForgedSide;
  scorer: string;
  assist: string | null;
  penalty: boolean;
  ownGoal: boolean;
}

/** One real match as a FORGED card shows it (08 §26.2): 4 starters (1 per line) + unshown starters + bench. */
export interface ForgedCardContent {
  title: LocalizedText;
  date: string | null;
  home: string;
  away: string;
  homeLogoUrl?: string | null;
  awayLogoUrl?: string | null;
  score: { home: number; away: number; extraTime: boolean; shootout: { home: number; away: number } | null };
  goals: ForgedGoal[];
  lineups: Record<
    'home' | 'away',
    {
      starters: ForgedStarter[];
      otherStarters?: string[];
      bench: string[];
      benchLines?: (LineupLine | null)[];
      benchRoles?: (string | null)[];
    }
  >;
}

/** The game-specific part of a round (08 §4). Entities are referenced by catalog `externalRef`. */
export type GameBody =
  | {
      gameType: 'BUZZER';
      answerKind: AnswerKind;
      steps: Partial<Record<Locale, string[]>>;
      explanation: LocalizedText | null;
      answerNumber: number | null;
    }
  | {
      gameType: 'CAREER';
      player: string;
      spells: { club: string; fromYear: number; toYear: number | null; loan: boolean }[];
    }
  | { gameType: 'WHO_IS_PLAYER'; player: string; clues: { kind: string; text: LocalizedText }[] }
  | { gameType: 'GRID'; rows: GridCriterion[]; cols: GridCriterion[] }
  | { gameType: 'MINES'; criteria: MinesCriterion[] }
  | { gameType: 'AUCTION'; lists: AuctionList[] }
  | { gameType: 'VAULT'; questions: VaultQuestion[] }
  | { gameType: 'HEX'; size: number; cells: HexCell[] }
  | {
      gameType: 'LINEUP';
      title: LocalizedText;
      /** The match without its teams; with `team` and `opponent`, absent from bundles built before them. */
      matchLine?: LocalizedText;
      team?: LineupTeam;
      opponent?: LineupTeam;
      slots: LineupSlot[];
      shown: string[];
      fake: string;
    }
  /** A rally seed (08 §15.4): accepted answers come from the link graph, not from the question (ADR-0024). */
  | { gameType: 'ONE_TWO'; seed: string }
  /** Dots and boxes on clubs, row by row (08 §16.4): a line's answers are the two clubs' common scorers in the link graph. */
  | { gameType: 'BRIDGE'; size: number; clubs: string[] }
  /** Five rooms on one chain of facts (08 §17.4): slot `r` holds room `r`'s one answer. */
  | { gameType: 'THREAD'; rooms: ThreadRoom[] }
  /** One secret footballer (08 §18.5): the players write the clues, slot 0 holds the secret for the last guess. */
  | { gameType: 'IMPOSTER'; secret: string }
  /** Stacked constraint cards (08 §20.5): the round is its base card; answers are the player facts (ADR-0027). */
  | { gameType: 'HIGH_PRESS'; baseCardId: string }
  /** Hide and hunt (08 §22.4): the round is its pool of players; the readings come from the radar profiles. */
  | { gameType: 'RADAR'; pool: { topic: string | null } }
  /** Secret entries scored when nobody else wrote them (08 §23.4): the same three lists as AUCTION. */
  | { gameType: 'EXCLUSIVE'; lists: AuctionList[] }
  /** Two real match cards, one per player (08 §26.6): card k's squads, benches and starters are slots 6k..6k+5. */
  | { gameType: 'FORGED'; cards: ForgedCardContent[] }
  /** A club × condition grid of size² cells (08 §25.4): slot `row * size + col` holds that cell's players. */
  | { gameType: 'SIEGE'; size: number; cells: SiegeCell[] };

/** Accepted answers of one slot: slot 0 for reveal games, 0..8 for grid cells (row * 3 + col). */
export interface AnswerSlot {
  slot: number;
  entities: string[];
}

/** One round of a game type. Everything here is what players see or what decides correctness. */
export interface GameContent {
  type: 'GAME';
  category: string;
  difficulty: number;
  body: GameBody;
  answers: AnswerSlot[];
  validUntil: Date | null;
}

export type QuestionContent = SingleChoiceContent | GameContent;

export interface Provenance {
  facts: string[];
  sources: string[];
  licenses: string[];
  kbVersion: string;
}

/** One question of a bundle, after its line was parsed. */
export interface BundleQuestion {
  externalKey: string;
  content: QuestionContent;
  provenance: Provenance;
  reviewedLocales: Locale[];
  /**
   * What the round is about, for room filters (ADR-0020, 07 §5.9). Kept out of `content`: a new tag changes no
   * content hash, so it never makes a new version of a question that was already served.
   */
  topics: string[];
}

/**
 * The locales a question can be played in. Career and grid text is built from catalog names,
 * which always exist in every locale, so those games (and mines) are available in all of them.
 */
export function localesOfQuestion(content: QuestionContent): Locale[] {
  if (content.type === 'SINGLE_CHOICE') return (Object.keys(content.locales) as Locale[]).sort();
  const { body } = content;
  switch (body.gameType) {
    case 'BUZZER':
      return (Object.keys(body.steps) as Locale[]).sort();
    case 'WHO_IS_PLAYER':
      return (Object.keys(body.clues[0]?.text ?? {}) as Locale[]).sort();
    case 'AUCTION':
    case 'EXCLUSIVE':
      return LOCALES.filter((locale) => body.lists.every((list) => list.title[locale] !== undefined)).sort();
    case 'VAULT':
      return LOCALES.filter((locale) => body.questions.every((question) => question.text[locale] !== undefined)).sort();
    case 'LINEUP':
      return LOCALES.filter((locale) => body.title[locale] !== undefined).sort();
    case 'FORGED':
      return LOCALES.filter((locale) => body.cards.every((card) => card.title[locale] !== undefined)).sort();
    case 'THREAD':
      return LOCALES.filter((locale) =>
        body.rooms.every(
          (room) => room.text[locale] !== undefined && (room.jumpText === null || room.jumpText[locale] !== undefined),
        ),
      ).sort();
    case 'HEX':
      return LOCALES.filter((locale) =>
        body.cells.every(
          (cell) =>
            cell.letter[locale] !== undefined &&
            cell.questions.every((question) => question.title[locale] !== undefined),
        ),
      ).sort();
    case 'SIEGE':
      return LOCALES.filter((locale) =>
        body.cells.every((cell) => cell.title[locale] !== undefined && cell.club.name[locale] !== undefined),
      ).sort();
    case 'CAREER':
    case 'GRID':
    case 'MINES':
    case 'ONE_TWO':
    case 'BRIDGE':
    case 'IMPOSTER':
    case 'HIGH_PRESS':
    case 'RADAR':
      return [...LOCALES].sort();
  }
}

/**
 * Plain text of a round in one locale, for moderation and reports. Career, grid and mines rounds are built
 * from catalog names at play time, so they have no text of their own.
 */
export function summaryTextOfQuestion(content: QuestionContent, locale: Locale): string {
  if (content.type === 'SINGLE_CHOICE') return content.locales[locale]?.text ?? '';
  const { body } = content;
  switch (body.gameType) {
    case 'BUZZER':
      return (body.steps[locale] ?? []).join(' ');
    case 'WHO_IS_PLAYER':
      return body.clues.map((clue) => clue.text[locale] ?? '').join(' · ');
    case 'AUCTION':
    case 'EXCLUSIVE':
      return body.lists.map((list) => list.title[locale] ?? '').join(' · ');
    case 'VAULT':
      return body.questions.map((question) => question.text[locale] ?? '').join(' · ');
    case 'HEX':
      return body.cells.map((cell) => cell.letter[locale] ?? '').join(' ');
    case 'LINEUP':
      return body.title[locale] ?? '';
    case 'FORGED':
      return body.cards.map((card) => card.title[locale] ?? '').join(' · ');
    case 'THREAD':
      return body.rooms.map((room) => room.text[locale] ?? '').join(' · ');
    case 'SIEGE':
      return body.cells.map((cell) => cell.title[locale] ?? '').join(' · ');
    case 'CAREER':
    case 'GRID':
    case 'MINES':
    case 'ONE_TWO':
    case 'BRIDGE':
    case 'IMPOSTER':
    case 'HIGH_PRESS':
    case 'RADAR':
      return '';
  }
}

/** What kind of entity (or a number) answers this round. */
export function answerKindOfGame(body: GameBody): AnswerKind {
  if (body.gameType === 'BUZZER') return body.answerKind;
  // A thread's rooms each have their own kind (`answerKindOfSlot`); the round's kind is the first room's.
  if (body.gameType === 'THREAD') return body.rooms[0]?.answerKind ?? 'PLAYER';
  return 'PLAYER';
}

/** What the answers of one slot must be: a thread room's own kind, otherwise the round's. */
export function answerKindOfSlot(body: GameBody, slot: number): AnswerKind {
  return body.gameType === 'THREAD' ? (body.rooms[slot]?.answerKind ?? 'PLAYER') : answerKindOfGame(body);
}

/** JSON with object keys sorted at every level, so the same content always gives the same text. */
function toCanonicalJson(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(toCanonicalJson).join(',')}]`;
  if (value instanceof Date) return JSON.stringify(value.toISOString());
  if (value !== null && typeof value === 'object') {
    const entries = Object.entries(value)
      .filter(([, entry]) => entry !== undefined)
      .sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
    return `{${entries.map(([key, entry]) => `${JSON.stringify(key)}:${toCanonicalJson(entry)}`).join(',')}}`;
  }
  return JSON.stringify(value);
}

/** Orders the parts whose order carries no meaning, so reordering them is not a content change. */
function withMeaninglessOrderRemoved(content: QuestionContent): QuestionContent {
  if (content.type === 'SINGLE_CHOICE') {
    return { ...content, options: [...content.options].sort((a, b) => a.position - b.position) };
  }
  const answers = [...content.answers]
    .sort((a, b) => a.slot - b.slot)
    .map((slot) => ({ slot: slot.slot, entities: [...slot.entities].sort() }));
  return { ...content, answers };
}

export function computeContentHash(content: QuestionContent): string {
  const canonical = toCanonicalJson(withMeaninglessOrderRemoved(content));
  return `sha256:${createHash('sha256').update(canonical).digest('hex')}`;
}
