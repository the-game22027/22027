import { Inject, Injectable } from '@nestjs/common';
import { listWordRunsInMatchingForm } from '../domain/name-normalizer';
import type { EntityKind } from '../domain/question-content';
import type { TypedAnswerRules } from '../domain/typed-text-judgement';
import {
  type CatalogEntityView,
  QUESTION_READ_REPOSITORY,
  type QuestionReadRepository,
} from './ports/question-read-repository';

@Injectable()
export class AnswerCatalogQuery {
  constructor(@Inject(QUESTION_READ_REPOSITORY) private readonly questions: QuestionReadRepository) {}

  /** Names in both locales: one battle can have players of both languages. */
  findEntitiesByIds(entityIds: readonly string[]): Promise<CatalogEntityView[]> {
    if (entityIds.length === 0) return Promise.resolve([]);
    return this.questions.findEntitiesByIds(entityIds);
  }

  /**
   * A catalog player a free text names, or null (08 §18.2 step 3): any full name or alias, or a distinctive single
   * name word such as "messi", matched in normalized form like typed answers. Clubs, countries and numbers pass.
   */
  findPlayerNamedInText(text: string, rules: TypedAnswerRules): Promise<string | null> {
    return this.questions.findPlayerNamedByAnyRun(listWordRunsInMatchingForm(text), rules.singleWordMaxSharedBy);
  }

  /** Plausible wrong answers: popular entities of the same kind that are not accepted (bots, 08 §3.3). */
  findDecoyEntityIds(kind: EntityKind, acceptedIds: readonly string[], limit: number): Promise<string[]> {
    return this.questions.findPopularEntityIdsOfKind(kind, acceptedIds, limit);
  }
}
