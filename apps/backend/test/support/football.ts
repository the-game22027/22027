import { randomUUID } from 'node:crypto';
import type { PrismaService } from '../../src/shared/infrastructure/persistence';

const team = (prisma: PrismaService, en: string, ar?: string) =>
  prisma.team.create({
    data: {
      id: randomUUID(),
      names: { en, ...(ar ? { ar } : {}) },
      type: 'CLUB',
      externalRefs: { test: randomUUID() },
    },
  });

/** An hour from now: always inside the prediction window, which runs to the end of tomorrow (03 §1.6). */
export const soon = (minutesLater = 0): string => new Date(Date.now() + (60 + minutesLater) * 60_000).toISOString();

export interface FixtureMatchOptions {
  readonly status?: 'SCHEDULED' | 'FINISHED' | 'POSTPONED';
  /** Offered for prediction (`prediction_offered_matches`); true unless a test checks the offer rules. */
  readonly offered?: boolean;
  readonly roundLabel?: string;
}

export async function createFixtureWorld(prisma: PrismaService) {
  const code = `T-${randomUUID()}`;
  const competition = await prisma.competition.create({
    data: {
      id: randomUUID(),
      code,
      names: { en: 'Test League', ar: 'دوري الاختبار' },
      type: 'LEAGUE',
      isNationalTeams: false,
    },
  });
  const season = await prisma.season.create({
    data: {
      id: randomUUID(),
      competitionId: competition.id,
      label: '2026-27',
      startsOn: new Date('2026-08-01'),
      endsOn: new Date('2027-05-31'),
    },
  });
  const home = await team(prisma, 'Liverpool', 'ليفربول');
  const away = await team(prisma, 'Everton');

  const createMatch = async (
    kickoffAt: string,
    statusOrOptions: FixtureMatchOptions['status'] | FixtureMatchOptions = 'SCHEDULED',
  ) => {
    const options = typeof statusOrOptions === 'object' ? statusOrOptions : { status: statusOrOptions };
    const match = await prisma.match.create({
      data: {
        id: randomUUID(),
        competitionId: competition.id,
        seasonId: season.id,
        homeTeamId: home.id,
        awayTeamId: away.id,
        kickoffAt: new Date(kickoffAt),
        status: options.status ?? 'SCHEDULED',
        roundLabel: options.roundLabel ?? null,
        provider: 'test',
        providerMatchId: randomUUID(),
      },
    });
    if (options.offered ?? true) {
      await prisma.predictionOfferedMatch.create({ data: { matchId: match.id, reason: 'BIG_TEAM' } });
    }
    return match;
  };

  return { competition, season, home, away, createMatch };
}
