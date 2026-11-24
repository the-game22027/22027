import { Inject, Injectable } from '@nestjs/common';
import type { Locale } from '@shared/kernel';
import type { GameType } from '../domain/question-content';
import { QUESTION_READ_REPOSITORY, type QuestionReadRepository } from './ports/question-read-repository';

/** One topic with the playable rounds of a game type at each difficulty (08 §8.1). */
export interface TopicWithRoundCounts {
  slug: string;
  names: { en: string; ar: string };
  /** Difficulty (1 to 5) → rounds; a difficulty without rounds is left out. */
  roundsByDifficulty: Partial<Record<number, number>>;
}

/** What rooms may filter on (ADR-0020, 07 §5.9): the topics bundles listed and how much content each holds. */
@Injectable()
export class TopicQuery {
  constructor(@Inject(QUESTION_READ_REPOSITORY) private readonly questions: QuestionReadRepository) {}

  /** The slugs no bundle has listed; empty when every slug is known. */
  findUnknownTopicSlugs(slugs: readonly string[]): Promise<string[]> {
    return this.questions.findUnknownTopicSlugs(slugs);
  }

  /**
   * Topics with published, playable content of the game type in the locale, by slug. Seen questions are not
   * subtracted: the count says what exists. `minAnswersPerSlot` is the grid's own selection rule (08 §6).
   */
  async findTopicsWithRoundCounts(
    gameType: GameType,
    locale: Locale,
    minAnswersPerSlot?: number,
  ): Promise<TopicWithRoundCounts[]> {
    const rows = await this.questions.countPlayableContentPerTopicAndDifficulty({
      gameType,
      count: 1,
      locales: [locale],
      ...(minAnswersPerSlot === undefined ? {} : { minAnswersPerSlot }),
    });
    const topics = new Map<string, TopicWithRoundCounts>();
    for (const { slug, names, difficulty, count } of rows) {
      const topic = topics.get(slug) ?? { slug, names, roundsByDifficulty: {} };
      topic.roundsByDifficulty[difficulty] = count;
      topics.set(slug, topic);
    }
    return [...topics.values()];
  }
}
