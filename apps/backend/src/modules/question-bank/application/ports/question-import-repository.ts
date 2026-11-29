import type { Locale } from '@shared/kernel';
import type { CatalogEntity, KnownEntity } from '../../domain/answer-catalog';
import type { LatestQuestionVersion, QuestionStatus } from '../../domain/import-decision';
import type { PassReading } from '../../domain/link-graph';
import type { BundlePressFacts, PressCardGroup } from '../../domain/press-facts';
import type { BundleQuestion, LocalizedText } from '../../domain/question-content';

export const QUESTION_IMPORT_REPOSITORY = Symbol('QUESTION_IMPORT_REPOSITORY');

export interface CategoryWrite {
  id: string;
  slug: string;
  names: { en: string; ar?: string };
}

export interface TopicWrite {
  slug: string;
  names: { en: string; ar: string };
}

export interface ImportBatchWrite {
  id: string;
  bundleVersion: string;
  checksum: string;
  catalogChecksum: string | null;
  linkGraphChecksum: string | null;
  pressFactsChecksum: string | null;
  generatorVersion: string;
  kbVersion: string;
  stats: Record<string, number>;
  importedAt: Date;
}

export interface ImportedBatchChecksums {
  checksum: string;
  catalogChecksum: string | null;
  linkGraphChecksum: string | null;
  pressFactsChecksum: string | null;
}

/** A HIGH_PRESS card as stored, with how many eligible active players it fits. */
export interface PressCardFit {
  group: PressCardGroup;
  eligiblePlayers: number;
}

/** A catalog entity with the id it gets if it is new (an existing entity keeps its id). */
export type CatalogEntityWrite = CatalogEntity & { id: string };

/** An entity the import found in the active catalog. */
export type ActiveEntity = KnownEntity & { id: string };

/** An evidence match with the id it gets (the whole graph is replaced, so every match is new). */
export interface LinkMatchWrite {
  id: string;
  key: string;
  evidence: LocalizedText;
}

/** A question row with its translations, options and accepted answers, ready to insert or to replace in place. */
export interface QuestionWrite {
  id: string;
  externalKey: string;
  keyVersion: number;
  contentHash: string;
  categoryId: string;
  status: QuestionStatus;
  question: BundleQuestion;
  /** One id per option, in the same order as the content's options (legacy multiple choice only). */
  optionIds: string[];
  /** Accepted answers of a game round, with catalog references already resolved to entity ids. */
  answerRows: { slot: number; entityId: string }[];
  importBatchId: string;
  at: Date;
}

export interface ReviewUpdate {
  questionId: string;
  newlyReviewedLocales: Locale[];
  approve: boolean;
}

export interface QuestionImportRepository {
  /** Serializes imports, so two bundles never decide against the same stale state. */
  waitForOtherImports(): Promise<void>;
  findBatchChecksums(bundleVersion: string): Promise<ImportedBatchChecksums | null>;
  insertBatch(batch: ImportBatchWrite): Promise<void>;
  /**
   * Makes the catalog exactly this list: new entities are added, existing ones updated (aliases replaced),
   * and active entities missing from the list are hidden, never deleted (battle history points at them).
   */
  replaceActiveCatalog(entities: readonly CatalogEntityWrite[], catalogVersion: string, at: Date): Promise<void>;
  findActiveEntities(externalRefs: readonly string[]): Promise<Map<string, ActiveEntity>>;
  /** Creates missing categories, renames existing ones; returns the id of every slug. */
  saveCategories(categories: readonly CategoryWrite[]): Promise<Map<string, string>>;
  /** Adds the bundle's topics and refreshes their names (07 §5.9); a topic is never removed, rooms may hold it. */
  saveTopics(topics: readonly TopicWrite[]): Promise<void>;
  /** The topics of questions kept as they were, so a new tag reaches rounds whose content did not change. */
  updateTopics(updates: readonly { questionId: string; topics: readonly string[] }[]): Promise<void>;
  findLatestVersions(externalKeys: readonly string[]): Promise<Map<string, LatestQuestionVersion>>;
  insertQuestions(questions: readonly QuestionWrite[]): Promise<void>;
  replaceContent(questions: readonly QuestionWrite[]): Promise<void>;
  recordReviews(updates: readonly ReviewUpdate[], at: Date): Promise<void>;
  /** A question belongs to the last bundle that contained it, so publishing that bundle covers it (07 §5.5). */
  moveQuestionsToBatch(questionIds: readonly string[], batchId: string): Promise<void>;
  disableQuestions(questionIds: readonly string[], reason: string, at: Date): Promise<void>;
  /**
   * Drops the links that touch an entity the catalog no longer lists, and counts again (08 §15.8). Runs after a
   * catalog without a graph, so a hidden name is never a legal ONE_TWO answer or a counted one.
   */
  pruneLinkGraphToActiveCatalog(): Promise<void>;
  /**
   * Positions (0-based) of the club pairs with no active player linked to both by `CONCEDED_TO`: a BRIDGE line
   * nobody can answer (08 §16.4). Reads the graph as this transaction sees it.
   */
  findClubPairsWithoutCommonScorer(pairs: readonly (readonly [string, string])[]): Promise<number[]>;
  /**
   * Makes the ONE_TWO link graph exactly these readings (08 §15.8): every old link, count and match is removed.
   * Every reference must be an active catalog entity and every match key one of `matches` (checked before).
   */
  replaceLinkGraph(matches: readonly LinkMatchWrite[], readings: readonly PassReading[]): Promise<void>;
  /**
   * Makes the HIGH_PRESS cards and facts exactly these (07 §5.5): every old card and fact is removed. Every fact
   * player must be an active catalog PLAYER (checked before).
   */
  replacePressFacts(pressFacts: BundlePressFacts): Promise<void>;
  /** The stored cards among `cardIds`, as this transaction sees them; ids that are not cards are missing. */
  findPressCardFits(cardIds: readonly string[]): Promise<Map<string, PressCardFit>>;
}
