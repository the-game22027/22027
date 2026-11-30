import { Inject, Injectable } from '@nestjs/common';
import {
  buildPressFactsIndex,
  checkCardsOfPlayer,
  listPlayersFittingCards,
  type PressCardCheck,
  type PressFactsIndex,
} from '../domain/press-facts-index';
import { buildRadarProfilesIndex, type CompleteRadarProfile, type RadarProfilesIndex } from '../domain/radar-profiles';
import type { TypedAnswerRules, TypedTextJudgement } from '../domain/typed-text-judgement';
import { AnswerChecker } from './answer-checker';
import { QUESTION_READ_REPOSITORY, type QuestionReadRepository } from './ports/question-read-repository';

/** What a typed proof named (08 §20.1 step 5): a player who fits every card, a burned one, or neither. */
export type PressProofJudgement =
  | { verdict: 'EMPTY' }
  | { verdict: 'RIGHT' | 'BURNED'; entityId: string; match: 'EXACT' | 'TYPO' }
  | { verdict: 'WRONG'; entityId: string | null; match: 'OTHER_ENTITY' | 'NONE' };

/**
 * What a typed RADAR guess named (08 §22.1 step 3): a player with a full profile, a known player we lack facts for,
 * or nobody we know.
 */
export type RadarGuessJudgement =
  | { verdict: 'EMPTY' }
  | { verdict: 'PLAYER'; profile: CompleteRadarProfile; match: 'EXACT' | 'TYPO' }
  | { verdict: 'NOT_IN_RECORDS'; entityId: string }
  | { verdict: 'UNKNOWN_PLAYER' };

/**
 * Reads of the HIGH_PRESS cards and player facts (08 §20.6, ADR-0027). The whole table sits in memory as bitsets,
 * built once per import: a deal or a check is then a few bitwise ANDs, with no query on the request path.
 */
@Injectable()
export class PlayerFactsQuery {
  private cached: Promise<PressFactsIndex> | null = null;
  private cachedRadar: Promise<RadarProfilesIndex> | null = null;

  constructor(
    @Inject(QUESTION_READ_REPOSITORY) private readonly questions: QuestionReadRepository,
    private readonly checker: AnswerChecker,
  ) {}

  /**
   * The index of the latest import. One small query checks the import id; the index is rebuilt only after a new
   * import (from any process: the CLI imports, the API serves), so a round never sees half of two imports.
   */
  async loadPressFactsIndex(): Promise<PressFactsIndex> {
    const version = (await this.questions.findLatestImportBatchId()) ?? 'none';
    const cached = this.cached;
    if (cached && (await cached).version === version) return cached;
    const building = this.buildIndex(version);
    this.cached = building;
    try {
      return await building;
    } catch (error) {
      if (this.cached === building) this.cached = null;
      throw error;
    }
  }

  /** The radar profiles of the latest import (08 §22.5), rebuilt only when the import id changes, as the facts. */
  async loadRadarProfilesIndex(): Promise<RadarProfilesIndex> {
    const version = (await this.questions.findLatestImportBatchId()) ?? 'none';
    const cached = this.cachedRadar;
    if (cached && (await cached).version === version) return cached;
    const building = this.buildRadarIndex(version);
    this.cachedRadar = building;
    try {
      return await building;
    } catch (error) {
      if (this.cachedRadar === building) this.cachedRadar = null;
      throw error;
    }
  }

  /**
   * Judges a typed guess against every player with a full profile, with the usual typo tolerance (08 §5.3). The
   * exact name of another catalog player is `NOT_IN_RECORDS`: we know him, but not all six of his facts.
   */
  async judgeRadarGuess(
    index: RadarProfilesIndex,
    text: string,
    rules: TypedAnswerRules,
  ): Promise<RadarGuessJudgement> {
    const judgement = await this.checker.judgeTypedTextAgainstCandidates(index.candidates, 'PLAYER', text, rules);
    if (judgement.verdict === 'EMPTY') return judgement;
    if (judgement.verdict === 'CORRECT') {
      const profile = index.byEntityId.get(judgement.entityId);
      if (profile) return { verdict: 'PLAYER', profile, match: judgement.match === 'TYPO' ? 'TYPO' : 'EXACT' };
    }
    if (judgement.verdict === 'WRONG' && judgement.entityId) {
      return { verdict: 'NOT_IN_RECORDS', entityId: judgement.entityId };
    }
    return { verdict: 'UNKNOWN_PLAYER' };
  }

  /** Every player (eligible or not) who fits all the cards. */
  findPlayersFittingCards(index: PressFactsIndex, cardIds: readonly string[]): string[] {
    return listPlayersFittingCards(index, cardIds);
  }

  /** ✓ or ✗ per card for one player, with the evidence of each ✓, for the reveal (08 §20.3). */
  checkCardsOfPlayer(index: PressFactsIndex, entityId: string, cardIds: readonly string[]): PressCardCheck[] {
    return checkCardsOfPlayer(index, entityId, cardIds);
  }

  /**
   * Judges a typed proof against the players who fit the stack, with the usual typo tolerance (08 §5.3); a burned
   * name loses ties to an unburned one, so a typo picks the name that can still be said.
   */
  async judgeTypedProof(
    index: PressFactsIndex,
    cardIds: readonly string[],
    text: string,
    rules: TypedAnswerRules,
    burnedEntityIds: readonly string[],
  ): Promise<PressProofJudgement> {
    const fitting = listPlayersFittingCards(index, cardIds);
    const candidates = await this.questions.findAnswerCandidatesByIds(fitting);
    const judgement: TypedTextJudgement = await this.checker.judgeTypedTextAgainstCandidates(
      candidates,
      'PLAYER',
      text,
      rules,
      burnedEntityIds,
    );
    if (judgement.verdict === 'EMPTY') return judgement;
    if (judgement.verdict === 'CORRECT') {
      const match = judgement.match === 'TYPO' ? 'TYPO' : 'EXACT';
      const verdict = burnedEntityIds.includes(judgement.entityId) ? 'BURNED' : 'RIGHT';
      return { verdict, entityId: judgement.entityId, match };
    }
    return {
      verdict: 'WRONG',
      entityId: judgement.entityId,
      match: judgement.match === 'OTHER_ENTITY' ? 'OTHER_ENTITY' : 'NONE',
    };
  }

  private async buildRadarIndex(version: string): Promise<RadarProfilesIndex> {
    const profiles = await this.questions.findCompleteRadarProfiles();
    const candidates = await this.questions.findAnswerCandidatesByIds(profiles.map((profile) => profile.entityId));
    return buildRadarProfilesIndex(version, profiles, candidates);
  }

  private async buildIndex(version: string): Promise<PressFactsIndex> {
    const [cards, facts] = await Promise.all([
      this.questions.findAllPressCards(),
      this.questions.findAllFactsOfActivePlayers(),
    ]);
    return buildPressFactsIndex(version, cards, facts);
  }
}
