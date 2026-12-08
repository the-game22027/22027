import { findOfferReason, type OfferCandidate, type OfferedCompetition } from './offered-matches';

const competitions = new Map<string, OfferedCompetition>([
  ['UEFA-CL', { code: 'UEFA-CL', offers: 'KNOCKOUT_OR_BIG_TEAMS' }],
  ['ENG-PL', { code: 'ENG-PL', offers: 'BIG_TEAMS', topOfTable: 6 }],
]);
const bigTeams = new Set(['liverpool', 'real-madrid']);
const match = (overrides: Partial<OfferCandidate>): OfferCandidate => ({
  competitionCode: 'ENG-PL',
  isKnockout: false,
  homeTeamId: 'brentford',
  awayTeamId: 'fulham',
  ...overrides,
});

describe('findOfferReason (DEC-102)', () => {
  it('offers every Champions League knockout match, big teams or not', () => {
    expect(findOfferReason(match({ competitionCode: 'UEFA-CL', isKnockout: true }), competitions, bigTeams)).toBe(
      'KNOCKOUT',
    );
  });

  it('offers a league-phase match only when a big team plays', () => {
    expect(findOfferReason(match({ competitionCode: 'UEFA-CL' }), competitions, bigTeams)).toBeNull();
    expect(
      findOfferReason(match({ competitionCode: 'UEFA-CL', awayTeamId: 'real-madrid' }), competitions, bigTeams),
    ).toBe('BIG_TEAM');
  });

  it('offers a league match when either side is a big team', () => {
    expect(findOfferReason(match({ homeTeamId: 'liverpool' }), competitions, bigTeams)).toBe('BIG_TEAM');
    expect(findOfferReason(match({}), competitions, bigTeams)).toBeNull();
  });

  it('does not treat a knockout round as special in a BIG_TEAMS competition', () => {
    expect(findOfferReason(match({ isKnockout: true }), competitions, bigTeams)).toBeNull();
  });

  it('never offers a competition the rules do not list', () => {
    expect(
      findOfferReason(match({ competitionCode: 'FRA-L1', homeTeamId: 'liverpool' }), competitions, bigTeams),
    ).toBeNull();
  });
});
