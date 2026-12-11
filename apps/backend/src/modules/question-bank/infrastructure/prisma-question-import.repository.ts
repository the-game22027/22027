import { Injectable } from '@nestjs/common';
import { TransactionHost } from '@nestjs-cls/transactional';
import { Prisma } from '@generated/prisma/client';
import type { PrismaService, TransactionalAdapterPrisma } from '@shared/infrastructure/persistence';
import type { Locale } from '@shared/kernel';
import type { PassReading } from '../domain/link-graph';
import type { BundlePressFacts, PressCardGroup } from '../domain/press-facts';
import type { EntityKind } from '../domain/question-content';
import { takeContentChangeLock } from './content-change-lock';
import type { LatestQuestionVersion } from '../domain/import-decision';
import { answerKindOfGame, localesOfQuestion, summaryTextOfQuestion } from '../domain/question-content';
import type {
  ActiveEntity,
  CatalogEntityWrite,
  CategoryWrite,
  ImportBatchWrite,
  ImportedBatchChecksums,
  LinkMatchWrite,
  PressCardFit,
  QuestionImportRepository,
  QuestionWrite,
  ReviewUpdate,
  TopicWrite,
} from '../application/ports/question-import-repository';

// Rows per statement when writing the catalog: big enough to be fast, small enough for Postgres' parameter limits.
const CATALOG_CHUNK_SIZE = 2_000;
// Link rows are four short values each: bigger chunks mean fewer round trips for about 730,000 rows.
const LINK_CHUNK_SIZE = 20_000;

const chunksOf = <T>(items: readonly T[], size: number): T[][] => {
  const chunks: T[][] = [];
  for (let start = 0; start < items.length; start += size) chunks.push(items.slice(start, start + size));
  return chunks;
};

/** The question columns that come from the bundle, shared by insert and replace. */
const contentColumns = ({ question, contentHash, categoryId, status, importBatchId, at }: QuestionWrite) => ({
  contentHash,
  type: question.content.type,
  ...(question.content.type === 'GAME'
    ? {
        gameType: question.content.body.gameType,
        answerKind: answerKindOfGame(question.content.body),
        content: question.content.body as unknown as Prisma.InputJsonValue,
      }
    : { gameType: null, answerKind: null, content: Prisma.DbNull }),
  categoryId,
  difficulty: question.content.difficulty,
  status,
  availableLocales: localesOfQuestion(question.content),
  provenance: question.provenance as unknown as Prisma.InputJsonValue,
  licenseFlags: [...new Set(question.provenance.licenses)],
  validUntil: question.content.validUntil,
  topics: question.topics,
  importBatchId,
  updatedAt: at,
});

const translationRows = ({ id, question }: QuestionWrite) =>
  localesOfQuestion(question.content).map((locale) => ({
    questionId: id,
    locale,
    text: summaryTextOfQuestion(question.content, locale),
    explanation: explanationOf(question, locale),
    humanReviewed: question.reviewedLocales.includes(locale),
  }));

const explanationOf = ({ content }: QuestionWrite['question'], locale: Locale): string | null => {
  if (content.type === 'SINGLE_CHOICE') return content.locales[locale]?.explanation ?? null;
  return content.body.gameType === 'BUZZER' ? (content.body.explanation?.[locale] ?? null) : null;
};

const optionsOf = ({ question }: QuestionWrite) =>
  question.content.type === 'SINGLE_CHOICE' ? question.content.options : [];

const optionRows = (write: QuestionWrite) =>
  optionsOf(write).map((option, index) => ({
    id: write.optionIds[index],
    questionId: write.id,
    position: option.position,
    isCorrect: option.isCorrect,
    entityRef: option.entityRef,
  }));

const optionTranslationRows = (write: QuestionWrite) =>
  optionsOf(write).flatMap((option, index) =>
    (Object.entries(option.locales) as [Locale, string][]).map(([locale, text]) => ({
      optionId: write.optionIds[index],
      locale,
      text,
    })),
  );

@Injectable()
export class PrismaQuestionImportRepository implements QuestionImportRepository {
  constructor(private readonly txHost: TransactionHost<TransactionalAdapterPrisma<PrismaService>>) {}

  async waitForOtherImports(): Promise<void> {
    await takeContentChangeLock(this.txHost.tx);
  }

  async findBatchChecksums(bundleVersion: string): Promise<ImportedBatchChecksums | null> {
    return this.txHost.tx.questionImportBatch.findUnique({
      where: { bundleVersion },
      select: { checksum: true, catalogChecksum: true, linkGraphChecksum: true, pressFactsChecksum: true },
    });
  }

  async insertBatch(batch: ImportBatchWrite): Promise<void> {
    await this.txHost.tx.questionImportBatch.create({ data: { ...batch, status: 'IMPORTED' } });
  }

  async replaceActiveCatalog(entities: readonly CatalogEntityWrite[], catalogVersion: string, at: Date): Promise<void> {
    const { tx } = this.txHost;
    for (const chunk of chunksOf(entities, CATALOG_CHUNK_SIZE)) {
      // One statement per chunk instead of one per entity: 20k+ entities would otherwise take minutes.
      const saved = await tx.$queryRaw<{ id: string }[]>`
        INSERT INTO answer_entities
          (id, external_ref, kind, names, popularity, search_forms, name_words, logo_url, catalog_version, status, updated_at)
        SELECT row.id, row.external_ref, row.kind::answer_kind, row.names::jsonb, row.popularity,
               ARRAY(SELECT json_array_elements_text(row.search_forms::json)), row.name_words::jsonb, row.logo_url,
               ${catalogVersion}, 'ACTIVE', ${at}
        FROM unnest(${chunk.map((e) => e.id)}::uuid[], ${chunk.map((e) => e.externalRef)}::text[],
                    ${chunk.map((e) => e.kind)}::text[], ${chunk.map((e) => JSON.stringify(e.names))}::text[],
                    ${chunk.map((e) => e.popularity)}::int[], ${chunk.map((e) => JSON.stringify(e.searchForms))}::text[],
                    ${chunk.map((e) => JSON.stringify(e.nameWords))}::text[],
                    ${chunk.map((e) => e.logoUrl ?? null)}::text[])
             AS row(id, external_ref, kind, names, popularity, search_forms, name_words, logo_url)
        ON CONFLICT (external_ref) DO UPDATE SET
          kind = EXCLUDED.kind, names = EXCLUDED.names, popularity = EXCLUDED.popularity,
          search_forms = EXCLUDED.search_forms, name_words = EXCLUDED.name_words, logo_url = EXCLUDED.logo_url, catalog_version = EXCLUDED.catalog_version,
          status = 'ACTIVE', updated_at = EXCLUDED.updated_at
        RETURNING id::text`;
      const savedIds = saved.map((row) => row.id);
      await tx.$executeRaw`DELETE FROM answer_entity_aliases WHERE entity_id = ANY(${savedIds}::uuid[])`;
      const aliases = chunk.flatMap((entity) =>
        (['en', 'ar'] as const).flatMap((locale) =>
          [...new Set(entity.aliases[locale])].map((alias) => ({ ref: entity.externalRef, locale, alias })),
        ),
      );
      if (aliases.length === 0) continue;
      await tx.$executeRaw`
        INSERT INTO answer_entity_aliases (entity_id, locale, alias)
        SELECT e.id, row.locale, row.alias
        FROM unnest(${aliases.map((a) => a.ref)}::text[], ${aliases.map((a) => a.locale)}::text[],
                    ${aliases.map((a) => a.alias)}::text[]) AS row(external_ref, locale, alias)
        JOIN answer_entities e ON e.external_ref = row.external_ref`;
    }
    await tx.$executeRaw`
      UPDATE answer_entities SET status = 'HIDDEN', updated_at = ${at}
      WHERE status = 'ACTIVE' AND NOT (external_ref = ANY(${entities.map((e) => e.externalRef)}::text[]))`;
  }

  async findActiveEntities(externalRefs: readonly string[]): Promise<Map<string, ActiveEntity>> {
    if (externalRefs.length === 0) return new Map();
    const rows = await this.txHost.tx.$queryRaw<
      { id: string; externalRef: string; kind: EntityKind; names: ActiveEntity['names'] }[]
    >`
      SELECT id::text, external_ref AS "externalRef", kind::text AS kind, names
      FROM answer_entities
      WHERE status = 'ACTIVE' AND external_ref = ANY(${[...new Set(externalRefs)]}::text[])`;
    return new Map(rows.map(({ externalRef, ...entity }) => [externalRef, entity]));
  }

  async saveCategories(categories: readonly CategoryWrite[]): Promise<Map<string, string>> {
    const ids = new Map<string, string>();
    for (const { id, slug, names } of categories) {
      const rows = await this.txHost.tx.$queryRaw<{ id: string }[]>`
        INSERT INTO question_categories (id, slug, names)
        VALUES (${id}::uuid, ${slug}, ${JSON.stringify(names)}::jsonb)
        ON CONFLICT (slug) DO UPDATE SET names = EXCLUDED.names
        RETURNING id::text`;
      ids.set(slug, rows[0].id);
    }
    return ids;
  }

  async saveTopics(topics: readonly TopicWrite[]): Promise<void> {
    for (const { slug, names } of topics) {
      await this.txHost.tx.$executeRaw`
        INSERT INTO question_topics (slug, names) VALUES (${slug}, ${JSON.stringify(names)}::jsonb)
        ON CONFLICT (slug) DO UPDATE SET names = EXCLUDED.names`;
    }
  }

  async updateTopics(updates: readonly { questionId: string; topics: readonly string[] }[]): Promise<void> {
    for (const chunk of chunksOf([...updates], 1_000)) {
      await this.txHost.tx.$executeRaw`
        UPDATE questions q
        SET topics = ARRAY(SELECT jsonb_array_elements_text(u.topics))
        FROM jsonb_to_recordset(${JSON.stringify(chunk.map(({ questionId, topics }) => ({ id: questionId, topics })))}::jsonb)
          AS u(id uuid, topics jsonb)
        WHERE q.id = u.id AND q.topics IS DISTINCT FROM ARRAY(SELECT jsonb_array_elements_text(u.topics))`;
    }
  }

  async findLatestVersions(externalKeys: readonly string[]): Promise<Map<string, LatestQuestionVersion>> {
    if (externalKeys.length === 0) return new Map();
    const rows = await this.txHost.tx.$queryRaw<(LatestQuestionVersion & { externalKey: string })[]>`
      SELECT DISTINCT ON (q.external_key)
             q.id::text, q.external_key AS "externalKey", q.key_version AS "keyVersion",
             q.content_hash AS "contentHash", q.status::text AS status,
             q.published_at IS NOT NULL AS "wasEverPublished", q.available_locales AS locales,
             ARRAY(SELECT t.locale FROM question_translations t
                   WHERE t.question_id = q.id AND t.human_reviewed ORDER BY t.locale) AS "reviewedLocales"
      FROM questions q
      WHERE q.external_key = ANY(${externalKeys}::text[])
      ORDER BY q.external_key, q.key_version DESC`;
    return new Map(rows.map(({ externalKey, ...latest }) => [externalKey, latest]));
  }

  async insertQuestions(questions: readonly QuestionWrite[]): Promise<void> {
    if (questions.length === 0) return;
    const { tx } = this.txHost;
    await tx.question.createMany({
      data: questions.map((write) => ({
        id: write.id,
        externalKey: write.externalKey,
        keyVersion: write.keyVersion,
        createdAt: write.at,
        ...contentColumns(write),
      })),
    });
    await this.insertChildren(questions);
  }

  async replaceContent(questions: readonly QuestionWrite[]): Promise<void> {
    if (questions.length === 0) return;
    const { tx } = this.txHost;
    const questionIds = questions.map((write) => write.id);
    await tx.questionOption.deleteMany({ where: { questionId: { in: questionIds } } });
    await tx.questionAnswer.deleteMany({ where: { questionId: { in: questionIds } } });
    await tx.questionTranslation.deleteMany({ where: { questionId: { in: questionIds } } });
    for (const write of questions) {
      await tx.question.update({ where: { id: write.id }, data: contentColumns(write) });
    }
    await this.insertChildren(questions);
  }

  async moveQuestionsToBatch(questionIds: readonly string[], batchId: string): Promise<void> {
    if (questionIds.length === 0) return;
    await this.txHost.tx.question.updateMany({
      where: { id: { in: [...questionIds] } },
      data: { importBatchId: batchId },
    });
  }

  async recordReviews(updates: readonly ReviewUpdate[], at: Date): Promise<void> {
    const { tx } = this.txHost;
    for (const { questionId, newlyReviewedLocales, approve } of updates) {
      await tx.questionTranslation.updateMany({
        where: { questionId, locale: { in: newlyReviewedLocales } },
        data: { humanReviewed: true },
      });
      if (approve) {
        await tx.question.updateMany({
          where: { id: questionId, status: 'DRAFT' },
          data: { status: 'APPROVED', updatedAt: at },
        });
      }
    }
  }

  async disableQuestions(questionIds: readonly string[], reason: string, at: Date): Promise<void> {
    if (questionIds.length === 0) return;
    await this.txHost.tx.question.updateMany({
      where: { id: { in: [...questionIds] }, status: { not: 'DISABLED' } },
      data: { status: 'DISABLED', disabledAt: at, disabledReason: reason, updatedAt: at },
    });
  }

  async pruneLinkGraphToActiveCatalog(): Promise<void> {
    const { tx } = this.txHost;
    const removed = await tx.$executeRaw`
      DELETE FROM entity_links l
      USING answer_entities e
      WHERE e.status <> 'ACTIVE' AND (e.id = l.from_entity_id OR e.id = l.to_entity_id)`;
    if (removed === 0) return;
    await tx.$executeRaw`DELETE FROM entity_link_counts`;
    await this.countLinks();
    await tx.$executeRaw`DELETE FROM link_matches m WHERE NOT EXISTS (SELECT 1 FROM entity_links l WHERE l.match_id = m.id)`;
  }

  async findClubPairsWithoutCommonScorer(pairs: readonly (readonly [string, string])[]): Promise<number[]> {
    if (pairs.length === 0) return [];
    const rows = await this.txHost.tx.$queryRaw<{ position: number }[]>`
      SELECT p.position::int - 1 AS position
      FROM unnest(${pairs.map(([first]) => first)}::uuid[], ${pairs.map(([, second]) => second)}::uuid[])
        WITH ORDINALITY AS p(first_id, second_id, position)
      WHERE NOT EXISTS (
        SELECT 1 FROM entity_links first_link
        JOIN entity_links second_link ON second_link.from_entity_id = p.second_id
          AND second_link.pass_type = first_link.pass_type AND second_link.to_entity_id = first_link.to_entity_id
        JOIN answer_entities e ON e.id = first_link.to_entity_id AND e.status = 'ACTIVE'
        WHERE first_link.from_entity_id = p.first_id AND first_link.pass_type = 'CONCEDED_TO')
      ORDER BY p.position`;
    return rows.map((row) => row.position);
  }

  async replaceLinkGraph(matches: readonly LinkMatchWrite[], readings: readonly PassReading[]): Promise<void> {
    const { tx } = this.txHost;
    // DELETE, not TRUNCATE: battles keep reading the old graph until this transaction commits.
    await tx.$executeRaw`DELETE FROM entity_links`;
    await tx.$executeRaw`DELETE FROM entity_link_counts`;
    await tx.$executeRaw`DELETE FROM link_matches`;
    for (const chunk of chunksOf(matches, CATALOG_CHUNK_SIZE)) {
      await tx.$executeRaw`
        INSERT INTO link_matches (id, external_key, evidence)
        SELECT row.id, row.external_key, row.evidence::jsonb
        FROM unnest(${chunk.map((m) => m.id)}::uuid[], ${chunk.map((m) => m.key)}::text[],
                    ${chunk.map((m) => JSON.stringify(m.evidence))}::text[]) AS row(id, external_key, evidence)`;
    }
    for (const chunk of chunksOf(readings, LINK_CHUNK_SIZE)) {
      await tx.$executeRaw`
        INSERT INTO entity_links (from_entity_id, pass_type, to_entity_id, match_id)
        SELECT f.id, row.pass_type::link_pass_type, t.id, m.id
        FROM unnest(${chunk.map((r) => r.fromRef)}::text[], ${chunk.map((r) => r.passType)}::text[],
                    ${chunk.map((r) => r.toRef)}::text[], ${chunk.map((r) => r.matchKey)}::text[])
             AS row(from_ref, pass_type, to_ref, match_key)
        JOIN answer_entities f ON f.external_ref = row.from_ref AND f.status = 'ACTIVE'
        JOIN answer_entities t ON t.external_ref = row.to_ref AND t.status = 'ACTIVE'
        JOIN link_matches m ON m.external_key = row.match_key`;
    }
    await this.countLinks();
  }

  async replacePressFacts({ cards, facts }: BundlePressFacts): Promise<void> {
    const { tx } = this.txHost;
    // DELETE, not TRUNCATE: battles keep reading the old facts until this transaction commits.
    await tx.$executeRaw`DELETE FROM player_facts`;
    await tx.$executeRaw`DELETE FROM player_profiles`;
    await tx.$executeRaw`DELETE FROM press_cards`;
    for (const chunk of chunksOf(cards, CATALOG_CHUNK_SIZE)) {
      await tx.$executeRaw`
        INSERT INTO press_cards (card_id, "group", parent_card_id, labels, entity_ref)
        SELECT row.card_id, row.card_group::press_card_group, row.parent_card_id, row.labels::jsonb, row.entity_ref
        FROM unnest(${chunk.map((c) => c.cardId)}::text[], ${chunk.map((c) => c.group)}::text[],
                    ${chunk.map((c) => c.parentCardId)}::text[], ${chunk.map((c) => JSON.stringify(c.labels))}::text[],
                    ${chunk.map((c) => c.entityRef)}::text[])
             AS row(card_id, card_group, parent_card_id, labels, entity_ref)`;
    }
    const rows = facts.flatMap((fact) =>
      fact.cards.map((cardId) => ({
        ref: fact.externalRef,
        cardId,
        eligible: fact.eligible,
        evidence: JSON.stringify(fact.evidence[cardId]),
      })),
    );
    for (const chunk of chunksOf(rows, LINK_CHUNK_SIZE)) {
      await tx.$executeRaw`
        INSERT INTO player_facts (entity_id, card_id, eligible, evidence)
        SELECT e.id, row.card_id, row.eligible, row.evidence::jsonb
        FROM unnest(${chunk.map((r) => r.ref)}::text[], ${chunk.map((r) => r.cardId)}::text[],
                    ${chunk.map((r) => r.eligible)}::boolean[], ${chunk.map((r) => r.evidence)}::text[])
             AS row(external_ref, card_id, eligible, evidence)
        JOIN answer_entities e ON e.external_ref = row.external_ref AND e.status = 'ACTIVE'`;
    }
    await this.insertRadarProfiles(facts);
  }

  /** RADAR profiles (08 §22.4) ride on the facts lines; a nation outside the active catalog is stored as null. */
  private async insertRadarProfiles(facts: BundlePressFacts['facts']): Promise<void> {
    const { tx } = this.txHost;
    const withProfile = facts.flatMap((fact) => (fact.profile ? [{ fact, profile: fact.profile }] : []));
    for (const chunk of chunksOf(withProfile, LINK_CHUNK_SIZE)) {
      await tx.$executeRaw`
        INSERT INTO player_profiles (entity_id, eligible, nation_entity_id, continent, line, born_year, ucl_titles,
                                     world_cup_status, ballon_dor, topics)
        SELECT e.id, row.eligible, n.id, row.continent, row.line, row.born_year, row.ucl_titles,
               row.world_cup_status, row.ballon_dor, string_to_array(row.topics, ',')
        FROM unnest(${chunk.map((r) => r.fact.externalRef)}::text[], ${chunk.map((r) => r.fact.eligible)}::boolean[],
                    ${chunk.map((r) => r.profile.nation)}::text[], ${chunk.map((r) => r.profile.continent)}::text[],
                    ${chunk.map((r) => r.profile.line)}::text[], ${chunk.map((r) => r.profile.bornYear)}::int[],
                    ${chunk.map((r) => r.profile.uclTitles)}::int[], ${chunk.map((r) => r.profile.worldCupStatus)}::text[],
                    ${chunk.map((r) => r.profile.ballonDor)}::int[], ${chunk.map((r) => r.profile.topics.join(','))}::text[])
             AS row(external_ref, eligible, nation_ref, continent, line, born_year, ucl_titles, world_cup_status,
                    ballon_dor, topics)
        JOIN answer_entities e ON e.external_ref = row.external_ref AND e.status = 'ACTIVE'
        LEFT JOIN answer_entities n ON n.external_ref = row.nation_ref AND n.status = 'ACTIVE'`;
    }
  }

  async findPressCardFits(cardIds: readonly string[]): Promise<Map<string, PressCardFit>> {
    if (cardIds.length === 0) return new Map();
    const rows = await this.txHost.tx.$queryRaw<{ card_id: string; card_group: string; eligible_players: number }[]>`
      SELECT c.card_id, c."group"::text AS card_group,
             count(e.id) FILTER (WHERE f.eligible)::int AS eligible_players
      FROM press_cards c
      LEFT JOIN player_facts f ON f.card_id = c.card_id
      LEFT JOIN answer_entities e ON e.id = f.entity_id AND e.status = 'ACTIVE'
      WHERE c.card_id = ANY(${[...new Set(cardIds)]}::text[])
      GROUP BY c.card_id, c."group"`;
    return new Map(
      rows.map((row) => [
        row.card_id,
        { group: row.card_group as PressCardGroup, eligiblePlayers: row.eligible_players },
      ]),
    );
  }

  private async countLinks(): Promise<void> {
    await this.txHost.tx.$executeRaw`
      INSERT INTO entity_link_counts (entity_id, pass_type, neighbour_count)
      SELECT from_entity_id, pass_type, count(*)::int FROM entity_links GROUP BY from_entity_id, pass_type`;
  }

  private async insertChildren(questions: readonly QuestionWrite[]): Promise<void> {
    const { tx } = this.txHost;
    await tx.questionTranslation.createMany({ data: questions.flatMap(translationRows) });
    await tx.questionOption.createMany({ data: questions.flatMap(optionRows) });
    await tx.questionOptionTranslation.createMany({ data: questions.flatMap(optionTranslationRows) });
    await tx.questionAnswer.createMany({
      data: questions.flatMap((write) => write.answerRows.map((row) => ({ questionId: write.id, ...row }))),
    });
  }
}
