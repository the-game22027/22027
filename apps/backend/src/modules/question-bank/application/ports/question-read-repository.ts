import type { Locale } from '@shared/kernel';
import type { PassType } from '../../domain/link-graph';
import type { PressCardView, StoredPlayerFact } from '../../domain/press-facts-index';
import type { CompleteRadarProfile } from '../../domain/radar-profiles';
import type { AnswerKind, EntityKind, GameBody, GameType, LocalizedText } from '../../domain/question-content';
import type { AnswerCandidate } from '../../domain/typed-text-judgement';

export const QUESTION_READ_REPOSITORY = Symbol('QUESTION_READ_REPOSITORY');

/** What every picked content id must match, whichever way it is picked. */
export interface ContentFilter {
  gameType: GameType;
  count: number;
  /** The content must be playable in every one of these locales. */
  locales: readonly Locale[];
  difficulties?: readonly number[];
  /** Any of these topic slugs (07 §5.9, DEC-64 b); missing or empty = no topic filter. */
  topics?: readonly string[];
  /** Grid only: every cell needs at least this many accepted answers (game config `minAnswersPerCell`). */
  minAnswersPerSlot?: number;
}

export interface ContentSelectionCriteria extends ContentFilter {
  excludeContentIds: readonly string[];
}

export interface StoredGameContent {
  id: string;
  gameType: GameType;
  answerKind: AnswerKind;
  difficulty: number;
  body: GameBody;
  answers: { slot: number; entityId: string }[];
}

export interface SlotAnswers {
  /** What answers of this slot are: the kind its accepted entities share (a THREAD room's own kind), else the round's. */
  roundAnswerKind: AnswerKind;
  candidates: AnswerCandidate[];
}

export interface CatalogEntityView {
  id: string;
  kind: EntityKind;
  names: { en: string; ar: string };
  popularity: number;
  /** Crest or flag; absent when the entity has none. */
  logoUrl?: string;
}

/** A neighbour of a ONE_TWO ball for one pass type, with what judging needs and the evidence match (08 §15.7). */
export interface LinkedAnswer extends AnswerCandidate {
  evidence: LocalizedText;
}

/** An entity linked to both of two balls by one pass type, with the evidence of each link (08 §16.7). */
export interface CommonNeighbour extends AnswerCandidate {
  evidence: [LocalizedText, LocalizedText];
}

/** Playable rounds of one topic at one difficulty (08 §8.1). */
export interface TopicRoundCount {
  slug: string;
  names: { en: string; ar: string };
  difficulty: number;
  count: number;
}

export interface QuestionReadRepository {
  /** Random ids of published, unexpired content matching the criteria; fewer when the bank is short. */
  pickRandomContentIds(criteria: ContentSelectionCriteria): Promise<string[]>;
  /** The first `filter.count` candidates, in the given order, that are published, unexpired and match the filter. */
  pickMatchingContentIdsInGivenOrder(filter: ContentFilter, candidateContentIds: readonly string[]): Promise<string[]>;
  findGameContent(contentId: string): Promise<StoredGameContent | null>;
  /** Entity ids by external ref, hidden entities included (old content may still point at them). */
  findEntityIdsByExternalRefs(externalRefs: readonly string[]): Promise<Map<string, string>>;
  /** The accepted answers of a slot with their forms; null when the content does not exist. */
  findSlotAnswers(contentId: string, slot: number): Promise<SlotAnswers | null>;
  /** An active entity of this kind with exactly this full name or alias form, not one of `excludeIds`. */
  findEntityIdNamedExactly(kind: AnswerKind, form: string, excludeIds: readonly string[]): Promise<string | null>;
  findEntitiesByIds(entityIds: readonly string[]): Promise<CatalogEntityView[]>;
  /**
   * The best known active player one of `runs` names: a full name or alias form, or a single name word shared by at
   * most `maxSharedBy` players (ADR-0021); null when none.
   */
  findPlayerNamedByAnyRun(runs: readonly string[], maxSharedBy: number): Promise<string | null>;
  /** The most popular active entities of a kind, without the given ids: plausible wrong answers for bots. */
  findPopularEntityIdsOfKind(kind: EntityKind, excludeIds: readonly string[], limit: number): Promise<string[]>;
  /** The slugs of `slugs` that no bundle manifest has listed. */
  findUnknownTopicSlugs(slugs: readonly string[]): Promise<string[]>;
  /** Content the filter would play (its `count` is ignored), counted per topic and difficulty; untagged content left out. */
  countPlayableContentPerTopicAndDifficulty(filter: ContentFilter): Promise<TopicRoundCount[]>;
  /** Every neighbour of the ball for this pass type (08 §15.8), the best known first. */
  findLinkedAnswers(ballEntityId: string, passType: PassType): Promise<LinkedAnswer[]>;
  /** Every entity linked to both balls by this pass type (08 §16.7), the best known first. */
  findCommonNeighbours(firstEntityId: string, secondEntityId: string, passType: PassType): Promise<CommonNeighbour[]>;
  /** Neighbours per pass type of the ball that are not among `burnedEntityIds`; pass types with none are left out. */
  countUnusedLinks(
    ballEntityId: string,
    burnedEntityIds: readonly string[],
  ): Promise<Partial<Record<PassType, number>>>;
  /** The id of the latest import: any import may change the cards, the facts or which players are active. */
  findLatestImportBatchId(): Promise<string | null>;
  /** Every HIGH_PRESS card (08 §20.2). */
  findAllPressCards(): Promise<PressCardView[]>;
  /** Every fact of an active catalog player, with the player's popularity (08 §20.6). */
  findAllFactsOfActivePlayers(): Promise<StoredPlayerFact[]>;
  /** RADAR (08 §22.4): the profiles of active players with every field known; incomplete ones are left out. */
  findCompleteRadarProfiles(): Promise<CompleteRadarProfile[]>;
  /** What judging a typed name needs, for these entities (any status: a burned name may since be hidden). */
  findAnswerCandidatesByIds(entityIds: readonly string[]): Promise<AnswerCandidate[]>;
}
