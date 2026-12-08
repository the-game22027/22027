/** How a competition offers its matches for prediction (DEC-102). */
export type OfferRule = 'KNOCKOUT_OR_BIG_TEAMS' | 'BIG_TEAMS';

/** MANUAL: offered by hand, outside the rules. */
export type OfferReason = 'KNOCKOUT' | 'BIG_TEAM' | 'MANUAL';

export interface OfferedCompetition {
  readonly code: string;
  readonly offers: OfferRule;
  /** Teams at this position or better in the league table count as big teams too (England: 6). */
  readonly topOfTable?: number;
}

export interface OfferCandidate {
  readonly competitionCode: string;
  readonly isKnockout: boolean;
  readonly homeTeamId: string;
  readonly awayTeamId: string;
}

/** Why the rules offer this match, or null when they do not (03 §1.6). */
export function findOfferReason(
  match: OfferCandidate,
  competitions: ReadonlyMap<string, OfferedCompetition>,
  bigTeamIds: ReadonlySet<string>,
): OfferReason | null {
  const competition = competitions.get(match.competitionCode);
  if (!competition) return null;
  if (competition.offers === 'KNOCKOUT_OR_BIG_TEAMS' && match.isKnockout) return 'KNOCKOUT';
  return bigTeamIds.has(match.homeTeamId) || bigTeamIds.has(match.awayTeamId) ? 'BIG_TEAM' : null;
}
