import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { Prisma } from '@generated/prisma/client';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { NameWord } from '../domain/answer-catalog';
import type { PassType } from '../domain/link-graph';
import type { PressCardView, StoredPlayerFact } from '../domain/press-facts-index';
import type { CompleteRadarProfile } from '../domain/radar-profiles';
import type { AnswerCandidate } from '../domain/typed-text-judgement';
import type { AnswerKind, EntityKind, GameBody, LocalizedText } from '../domain/question-content';
import type {
  CatalogEntityView,
  CommonNeighbour,
  ContentFilter,
  ContentSelectionCriteria,
  LinkedAnswer,
  QuestionReadRepository,
  SlotAnswers,
  StoredGameContent,
  TopicRoundCount,
} from '../application/ports/question-read-repository';

const CATALOG_ENTITY_COLUMNS = { id: true, kind: true, names: true, popularity: true, logoUrl: true } as const;

type CatalogEntityRow = Prisma.AnswerEntityGetPayload<{ select: typeof CATALOG_ENTITY_COLUMNS }>;

const catalogEntityOf = (row: CatalogEntityRow): CatalogEntityView => ({
  id: row.id,
  kind: row.kind as EntityKind,
  names: row.names as unknown as CatalogEntityView['names'],
  popularity: row.popularity,
  ...(row.logoUrl ? { logoUrl: row.logoUrl } : {}),
});

@Injectable()
export class PrismaQuestionReadRepository implements QuestionReadRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async pickRandomContentIds(criteria: ContentSelectionCriteria): Promise<string[]> {
    // ORDER BY random() reads every matching row; fine for thousands per game type (08 §5.4).
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT q.id FROM questions q
      WHERE ${buildPlayableContentCondition(criteria)}
        AND NOT (q.id = ANY(${[...criteria.excludeContentIds]}::uuid[]))
      ORDER BY random()
      LIMIT ${criteria.count}`;
    return rows.map((row) => row.id);
  }

  async pickMatchingContentIdsInGivenOrder(
    filter: ContentFilter,
    candidateContentIds: readonly string[],
  ): Promise<string[]> {
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT q.id FROM unnest(${[...candidateContentIds]}::uuid[]) WITH ORDINALITY AS c(id, position)
      JOIN questions q ON q.id = c.id
      WHERE ${buildPlayableContentCondition(filter)}
      ORDER BY c.position
      LIMIT ${filter.count}`;
    return rows.map((row) => row.id);
  }

  async findUnknownTopicSlugs(slugs: readonly string[]): Promise<string[]> {
    if (slugs.length === 0) return [];
    const known = await this.txHost.tx.questionTopic.findMany({
      where: { slug: { in: [...slugs] } },
      select: { slug: true },
    });
    const knownSlugs = new Set(known.map((topic) => topic.slug));
    return slugs.filter((slug) => !knownSlugs.has(slug));
  }

  async countPlayableContentPerTopicAndDifficulty(filter: ContentFilter): Promise<TopicRoundCount[]> {
    const rows = await this.txHost.tx.$queryRaw<(Omit<TopicRoundCount, 'names'> & { names: unknown })[]>`
      SELECT t.slug, t.names, q.difficulty, count(*)::int AS count
      FROM questions q
      CROSS JOIN LATERAL unnest(q.topics) AS tag(slug)
      JOIN question_topics t ON t.slug = tag.slug
      WHERE ${buildPlayableContentCondition(filter)}
      GROUP BY t.slug, t.names, q.difficulty
      ORDER BY t.slug, q.difficulty`;
    return rows.map((row) => ({ ...row, names: row.names as TopicRoundCount['names'] }));
  }

  async findGameContent(contentId: string): Promise<StoredGameContent | null> {
    const row = await this.txHost.tx.question.findUnique({
      where: { id: contentId },
      select: {
        id: true,
        gameType: true,
        answerKind: true,
        difficulty: true,
        content: true,
        answers: { select: { slot: true, entityId: true } },
      },
    });
    // Legacy multiple choice rows have no game columns and are never played (ADR-0015).
    if (!row?.gameType || !row.answerKind || row.content === null) return null;
    return {
      id: row.id,
      gameType: row.gameType,
      answerKind: row.answerKind,
      difficulty: row.difficulty,
      body: row.content as unknown as GameBody,
      answers: row.answers,
    };
  }

  async findEntityIdsByExternalRefs(externalRefs: readonly string[]): Promise<Map<string, string>> {
    if (externalRefs.length === 0) return new Map();
    const rows = await this.txHost.tx.answerEntity.findMany({
      where: { externalRef: { in: [...new Set(externalRefs)] } },
      select: { id: true, externalRef: true },
    });
    return new Map(rows.map((row) => [row.externalRef, row.id]));
  }

  async findSlotAnswers(contentId: string, slot: number): Promise<SlotAnswers | null> {
    const question = await this.txHost.tx.question.findUnique({
      where: { id: contentId },
      select: {
        answerKind: true,
        answers: {
          where: { slot },
          select: {
            entity: { select: { id: true, kind: true, popularity: true, searchForms: true, nameWords: true } },
          },
        },
      },
    });
    if (!question?.answerKind) return null;
    // A THREAD room has its own kind (a club, then a player…); its one accepted entity says which.
    const slotKinds = new Set(question.answers.map(({ entity }) => entity.kind));
    const [slotKind] = slotKinds;
    return {
      roundAnswerKind: slotKinds.size === 1 && slotKind !== undefined ? slotKind : question.answerKind,
      candidates: question.answers.map(({ entity }) => ({
        entityId: entity.id,
        popularity: entity.popularity,
        searchForms: entity.searchForms,
        nameWords: entity.nameWords as unknown as NameWord[],
      })),
    };
  }

  async findEntityIdNamedExactly(
    kind: AnswerKind,
    form: string,
    excludeIds: readonly string[],
  ): Promise<string | null> {
    // `@>` lets Postgres use the GIN index on search_forms.
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT id::text FROM answer_entities
      WHERE search_forms @> ARRAY[${form}]::text[]
        AND kind = ${kind}::answer_kind
        AND status = 'ACTIVE'
        AND NOT (id = ANY(${[...excludeIds]}::uuid[]))
      ORDER BY popularity DESC, id
      LIMIT 1`;
    return rows[0]?.id ?? null;
  }

  async findPlayerNamedByAnyRun(runs: readonly string[], maxSharedBy: number): Promise<string | null> {
    if (runs.length === 0) return null;
    // `&&` (any in common) uses the GIN index on search_forms; name words are read only for players, the catalog's
    // largest kind, which is fine at one clue per turn (08 §18.7).
    const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
      SELECT id::text FROM answer_entities
      WHERE kind = 'PLAYER'::answer_kind
        AND status = 'ACTIVE'
        AND (
          search_forms && ${[...runs]}::text[]
          OR EXISTS (
            SELECT 1 FROM jsonb_array_elements(name_words) AS word
            WHERE word->>'form' = ANY(${[...runs]}::text[]) AND (word->>'sharedBy')::int <= ${maxSharedBy}
          )
        )
      ORDER BY popularity DESC, id
      LIMIT 1`;
    return rows[0]?.id ?? null;
  }

  async findEntitiesByIds(entityIds: readonly string[]): Promise<CatalogEntityView[]> {
    const rows = await this.txHost.tx.answerEntity.findMany({
      where: { id: { in: [...new Set(entityIds)] } },
      select: CATALOG_ENTITY_COLUMNS,
    });
    return rows.map(catalogEntityOf);
  }

  async findLinkedAnswers(ballEntityId: string, passType: PassType): Promise<LinkedAnswer[]> {
    // The primary key (from_entity_id, pass_type, to_entity_id) finds these rows without reading the rest.
    const rows = await this.txHost.tx.$queryRaw<
      { entityId: string; popularity: number; searchForms: string[]; nameWords: unknown; evidence: unknown }[]
    >`
      SELECT e.id::text AS "entityId", e.popularity, e.search_forms AS "searchForms", e.name_words AS "nameWords",
             m.evidence
      FROM entity_links l
      JOIN answer_entities e ON e.id = l.to_entity_id AND e.status = 'ACTIVE'
      JOIN link_matches m ON m.id = l.match_id
      WHERE l.from_entity_id = ${ballEntityId}::uuid AND l.pass_type = ${passType}::link_pass_type
      ORDER BY e.popularity DESC, e.id`;
    return rows.map((row) => ({
      entityId: row.entityId,
      popularity: row.popularity,
      searchForms: row.searchForms,
      nameWords: row.nameWords as NameWord[],
      evidence: row.evidence as LocalizedText,
    }));
  }

  async findCommonNeighbours(
    firstEntityId: string,
    secondEntityId: string,
    passType: PassType,
  ): Promise<CommonNeighbour[]> {
    // Both sides are primary-key lookups (from_entity_id, pass_type, …), joined on the neighbour.
    const rows = await this.txHost.tx.$queryRaw<
      {
        entityId: string;
        popularity: number;
        searchForms: string[];
        nameWords: unknown;
        firstEvidence: unknown;
        secondEvidence: unknown;
      }[]
    >`
      SELECT e.id::text AS "entityId", e.popularity, e.search_forms AS "searchForms", e.name_words AS "nameWords",
             first_match.evidence AS "firstEvidence", second_match.evidence AS "secondEvidence"
      FROM entity_links first_link
      JOIN entity_links second_link ON second_link.from_entity_id = ${secondEntityId}::uuid
        AND second_link.pass_type = first_link.pass_type AND second_link.to_entity_id = first_link.to_entity_id
      JOIN answer_entities e ON e.id = first_link.to_entity_id AND e.status = 'ACTIVE'
      JOIN link_matches first_match ON first_match.id = first_link.match_id
      JOIN link_matches second_match ON second_match.id = second_link.match_id
      WHERE first_link.from_entity_id = ${firstEntityId}::uuid AND first_link.pass_type = ${passType}::link_pass_type
      ORDER BY e.popularity DESC, e.id`;
    return rows.map((row) => ({
      entityId: row.entityId,
      popularity: row.popularity,
      searchForms: row.searchForms,
      nameWords: row.nameWords as NameWord[],
      evidence: [row.firstEvidence as LocalizedText, row.secondEvidence as LocalizedText],
    }));
  }

  async countUnusedLinks(
    ballEntityId: string,
    burnedEntityIds: readonly string[],
  ): Promise<Partial<Record<PassType, number>>> {
    const rows = await this.txHost.tx.$queryRaw<{ passType: PassType; unused: number }[]>`
      SELECT c.pass_type::text AS "passType", c.neighbour_count - coalesce(burned.count, 0) AS unused
      FROM entity_link_counts c
      LEFT JOIN (
        SELECT pass_type, count(*)::int AS count FROM entity_links
        WHERE from_entity_id = ${ballEntityId}::uuid AND to_entity_id = ANY(${[...burnedEntityIds]}::uuid[])
        GROUP BY pass_type
      ) burned ON burned.pass_type = c.pass_type
      WHERE c.entity_id = ${ballEntityId}::uuid`;
    return Object.fromEntries(rows.filter((row) => row.unused > 0).map((row) => [row.passType, row.unused]));
  }

  async findPopularEntityIdsOfKind(kind: EntityKind, excludeIds: readonly string[], limit: number): Promise<string[]> {
    const rows = await this.txHost.tx.answerEntity.findMany({
      where: { kind, status: 'ACTIVE', id: { notIn: [...excludeIds] } },
      orderBy: [{ popularity: 'desc' }, { id: 'asc' }],
      take: limit,
      select: { id: true },
    });
    return rows.map((row) => row.id);
  }

  async findLatestImportBatchId(): Promise<string | null> {
    const latest = await this.txHost.tx.questionImportBatch.findFirst({
      orderBy: { importedAt: 'desc' },
      select: { id: true },
    });
    return latest?.id ?? null;
  }

  async findAllPressCards(): Promise<PressCardView[]> {
    const rows = await this.txHost.tx.pressCard.findMany({
      select: { cardId: true, group: true, parentCardId: true, labels: true },
      orderBy: { cardId: 'asc' },
    });
    return rows.map((row) => ({
      cardId: row.cardId,
      group: row.group,
      parentCardId: row.parentCardId,
      labels: row.labels as unknown as LocalizedText,
    }));
  }

  async findAllFactsOfActivePlayers(): Promise<StoredPlayerFact[]> {
    return this.txHost.tx.$queryRaw<StoredPlayerFact[]>`
      SELECT f.entity_id::text AS "entityId", e.popularity, f.eligible, f.card_id AS "cardId", f.evidence
      FROM player_facts f
      JOIN answer_entities e ON e.id = f.entity_id AND e.status = 'ACTIVE' AND e.kind = 'PLAYER'`;
  }

  async findCompleteRadarProfiles(): Promise<CompleteRadarProfile[]> {
    return this.txHost.tx.$queryRaw<CompleteRadarProfile[]>`
      SELECT p.entity_id::text AS "entityId", e.popularity, p.eligible, p.nation_entity_id::text AS "nationEntityId",
             p.continent, p.line, p.born_year AS "bornYear", p.ucl_titles AS "uclTitles",
             p.world_cup_status AS "worldCupStatus", p.ballon_dor AS "ballonDor", p.topics
      FROM player_profiles p
      JOIN answer_entities e ON e.id = p.entity_id AND e.status = 'ACTIVE' AND e.kind = 'PLAYER'
      WHERE p.nation_entity_id IS NOT NULL AND p.continent IS NOT NULL AND p.line IS NOT NULL
        AND p.born_year IS NOT NULL AND p.ucl_titles IS NOT NULL AND p.world_cup_status IS NOT NULL
        AND p.ballon_dor IS NOT NULL`;
  }

  async findAnswerCandidatesByIds(entityIds: readonly string[]): Promise<AnswerCandidate[]> {
    if (entityIds.length === 0) return [];
    const rows = await this.txHost.tx.answerEntity.findMany({
      where: { id: { in: [...new Set(entityIds)] } },
      select: { id: true, popularity: true, searchForms: true, nameWords: true },
    });
    return rows.map((row) => ({
      entityId: row.id,
      popularity: row.popularity,
      searchForms: row.searchForms,
      nameWords: row.nameWords as unknown as NameWord[],
    }));
  }
}

/** Published, unexpired content of the filter's game type, playable in its locales (08 §5.4). Table alias `q`. */
function buildPlayableContentCondition(filter: ContentFilter): Prisma.Sql {
  const difficultyFilter = filter.difficulties
    ? Prisma.sql`AND q.difficulty = ANY(${[...filter.difficulties]}::int[])`
    : Prisma.empty;
  // `&&` (shares any element) runs on the GIN index of `topics` (08 §8.1).
  const topicFilter = filter.topics?.length ? Prisma.sql`AND q.topics && ${[...filter.topics]}::text[]` : Prisma.empty;
  const answersPerSlotFilter =
    filter.minAnswersPerSlot === undefined
      ? Prisma.empty
      : Prisma.sql`AND NOT EXISTS (
          SELECT 1 FROM question_answers a WHERE a.question_id = q.id
          GROUP BY a.slot HAVING count(*) < ${filter.minAnswersPerSlot})`;
  return Prisma.sql`q.status = 'PUBLISHED'
    AND q.game_type = ${filter.gameType}::battle_game_type
    AND q.available_locales @> ${[...filter.locales]}::text[]
    AND (q.valid_until IS NULL OR q.valid_until > now())
    ${difficultyFilter}
    ${topicFilter}
    ${answersPerSlotFilter}`;
}
