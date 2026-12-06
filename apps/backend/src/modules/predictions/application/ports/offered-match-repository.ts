import type { OfferedCompetition, OfferReason } from '../../domain/offered-matches';

/** A big team on the fixed list, found by its provider refs (`Team.externalRefs`). */
export interface BigTeam {
  readonly name: string;
  readonly country: string;
  readonly refs: Readonly<Record<string, string>>;
}

/** The offer rules file (03 §1.6, DEC-102). */
export interface OfferRules {
  readonly competitions: readonly OfferedCompetition[];
  readonly bigTeams: readonly BigTeam[];
}

export interface MatchOffer {
  readonly matchId: string;
  readonly reason: OfferReason;
}

export interface OfferedMatchRepository {
  /** The ones among these that are offered already. */
  listOfferedMatchIds(matchIds: readonly string[]): Promise<string[]>;
  /** Adds the offers; an offer that exists already is left as it is. */
  offerMatches(offers: readonly MatchOffer[]): Promise<void>;
}

export const OFFER_RULES = Symbol('OFFER_RULES');
export const OFFERED_MATCH_REPOSITORY = Symbol('OFFERED_MATCH_REPOSITORY');
