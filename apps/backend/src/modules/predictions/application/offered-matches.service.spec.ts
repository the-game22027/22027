import type { FootballQuery, MatchView } from '@modules/football';
import type { WeekCalendarQuery } from '@modules/leaderboards';
import type { AppConfig } from '@shared/infrastructure/config';
import { FixedClock } from '@shared/kernel';
import { OfferedMatchesService } from './offered-matches.service';
import type { OfferedMatchRepository, OfferRules } from './ports/offered-match-repository';

const rules: OfferRules = {
  competitions: [{ code: 'ENG-PL', offers: 'BIG_TEAMS', topOfTable: 6 }],
  bigTeams: [{ name: 'Liverpool', country: 'GB', refs: { mock: 'liverpool' } }],
};
const day = { startsAt: new Date('2026-12-07T00:00:00Z'), endsAt: new Date('2026-12-09T00:00:00Z') };

function matchView(id: string, homeTeamId: string): MatchView {
  return {
    id,
    competition: { code: 'ENG-PL' },
    roundLabel: 'Matchday 1',
    homeTeam: { id: homeTeamId },
    awayTeam: { id: 'other' },
  } as unknown as MatchView;
}

function buildService(matches: MatchView[]) {
  const clock = new FixedClock('2026-12-08T10:00:00Z');
  const offered = {
    listOfferedMatchIds: jest.fn().mockResolvedValue([]),
    offerMatches: jest.fn().mockResolvedValue(undefined),
  } satisfies OfferedMatchRepository;
  const football = {
    listMatchesKickingOffBetween: jest.fn().mockResolvedValue(matches),
    findTeamIdsByProviderRefs: jest.fn().mockResolvedValue(['liverpool-id']),
    findTeamIdsInTopOfTable: jest.fn().mockResolvedValue([]),
  };
  const calendar = { listDaysOfWeekSoFarAndTomorrow: () => [day] };
  const service = new OfferedMatchesService(
    offered,
    rules,
    clock,
    football as unknown as FootballQuery,
    calendar as unknown as WeekCalendarQuery,
    { predictions: { bigTeamCacheMs: 60_000 } } as AppConfig,
  );
  return { service, clock, offered, football };
}

describe('OfferedMatchesService big-team lookup', () => {
  it('looks the big teams up once for many reads inside the cache time', async () => {
    const { service, football } = buildService([matchView('m1', 'liverpool-id'), matchView('m2', 'nobody')]);
    await service.findOfferedWindow();
    await service.findOfferedWindow();
    expect(football.findTeamIdsByProviderRefs).toHaveBeenCalledTimes(1);
    expect(football.findTeamIdsInTopOfTable).toHaveBeenCalledTimes(1);
  });

  it('shares one lookup between reads that run at the same time', async () => {
    const { service, football } = buildService([matchView('m2', 'nobody')]);
    await Promise.all([service.findOfferedWindow(), service.findOfferedWindow(), service.findOfferedWindow()]);
    expect(football.findTeamIdsByProviderRefs).toHaveBeenCalledTimes(1);
  });

  it('looks them up again after the cache time passed', async () => {
    const { service, clock, football } = buildService([matchView('m2', 'nobody')]);
    await service.findOfferedWindow();
    clock.set('2026-12-08T10:02:00Z');
    await service.findOfferedWindow();
    expect(football.findTeamIdsByProviderRefs).toHaveBeenCalledTimes(2);
  });

  it('writes only the new offers, and nothing when no match is new', async () => {
    const { service, offered } = buildService([matchView('m1', 'liverpool-id'), matchView('m2', 'nobody')]);
    const window = await service.findOfferedWindow();
    expect(offered.offerMatches).toHaveBeenCalledWith([{ matchId: 'm1', reason: 'BIG_TEAM' }]);
    expect(window.matches.map((match) => match.id)).toEqual(['m1']);
    offered.offerMatches.mockClear();
    offered.listOfferedMatchIds.mockResolvedValue(['m1']);
    await service.findOfferedWindow();
    expect(offered.offerMatches).not.toHaveBeenCalled();
  });
});
