import type { LocalizedNames } from '../../domain/localized-names';
import type { ProviderCompetition } from '../../application/ports/football-data-provider';

export interface ApiFootballCompetitionDefinition {
  readonly leagueId: number;
  readonly code: string;
  readonly names: LocalizedNames;
  readonly type: 'LEAGUE' | 'CUP' | 'INTERNATIONAL_TOURNAMENT' | 'FRIENDLY';
  readonly countryCode: string | null;
  readonly isNationalTeams: boolean;
}

/**
 * Curated API-Football league catalog aligned with our competition codes (top-5 European leagues,
 * UEFA club competitions, and major national-team competitions). Keeping this static avoids burning
 * per-league API calls on every sync run.
 */
export const DEFAULT_API_FOOTBALL_COMPETITIONS: readonly ApiFootballCompetitionDefinition[] = [
  {
    leagueId: 39,
    code: 'ENG-PL',
    names: { en: 'Premier League', ar: 'الدوري الإنجليزي الممتاز' },
    type: 'LEAGUE',
    countryCode: 'GB',
    isNationalTeams: false,
  },
  {
    leagueId: 140,
    code: 'ESP-LL',
    names: { en: 'La Liga', ar: 'الدوري الإسباني' },
    type: 'LEAGUE',
    countryCode: 'ES',
    isNationalTeams: false,
  },
  {
    leagueId: 135,
    code: 'ITA-SA',
    names: { en: 'Serie A', ar: 'الدوري الإيطالي' },
    type: 'LEAGUE',
    countryCode: 'IT',
    isNationalTeams: false,
  },
  {
    leagueId: 78,
    code: 'GER-BL',
    names: { en: 'Bundesliga', ar: 'الدوري الألماني' },
    type: 'LEAGUE',
    countryCode: 'DE',
    isNationalTeams: false,
  },
  {
    leagueId: 61,
    code: 'FRA-L1',
    names: { en: 'Ligue 1', ar: 'الدوري الفرنسي' },
    type: 'LEAGUE',
    countryCode: 'FR',
    isNationalTeams: false,
  },
  {
    leagueId: 2,
    code: 'UEFA-CL',
    names: { en: 'UEFA Champions League', ar: 'دوري أبطال أوروبا' },
    type: 'CUP',
    countryCode: null,
    isNationalTeams: false,
  },
  {
    leagueId: 3,
    code: 'UEFA-EL',
    names: { en: 'UEFA Europa League', ar: 'الدوري الأوروبي' },
    type: 'CUP',
    countryCode: null,
    isNationalTeams: false,
  },
  {
    leagueId: 10,
    code: 'INTL-FRIENDLY',
    names: { en: 'International Friendlies', ar: 'مباريات دولية ودية' },
    type: 'FRIENDLY',
    countryCode: null,
    isNationalTeams: true,
  },
  {
    leagueId: 32,
    code: 'FIFA-WCQ-EUR',
    names: { en: 'World Cup Qualifiers — Europe', ar: 'تصفيات كأس العالم — أوروبا' },
    type: 'INTERNATIONAL_TOURNAMENT',
    countryCode: null,
    isNationalTeams: true,
  },
  {
    leagueId: 29,
    code: 'FIFA-WCQ-AFR',
    names: { en: 'World Cup Qualifiers — Africa', ar: 'تصفيات كأس العالم — أفريقيا' },
    type: 'INTERNATIONAL_TOURNAMENT',
    countryCode: null,
    isNationalTeams: true,
  },
  {
    leagueId: 30,
    code: 'FIFA-WCQ-ASI',
    names: { en: 'World Cup Qualifiers — Asia', ar: 'تصفيات كأس العالم — آسيا' },
    type: 'INTERNATIONAL_TOURNAMENT',
    countryCode: null,
    isNationalTeams: true,
  },
  {
    leagueId: 34,
    code: 'FIFA-WCQ-SAM',
    names: { en: 'World Cup Qualifiers — South America', ar: 'تصفيات كأس العالم — أمريكا الجنوبية' },
    type: 'INTERNATIONAL_TOURNAMENT',
    countryCode: null,
    isNationalTeams: true,
  },
];

const BY_LEAGUE_ID = new Map<number, ApiFootballCompetitionDefinition>(
  DEFAULT_API_FOOTBALL_COMPETITIONS.map((competition) => [competition.leagueId, competition]),
);

/**
 * Resolves the active competition catalog from optional configured league IDs.
 * Unknown IDs get a deterministic fallback entry so custom leagues can be opted in via env config.
 */
export function resolveConfiguredApiFootballCompetitions(
  configuredLeagueIds: readonly number[],
): readonly ApiFootballCompetitionDefinition[] {
  if (configuredLeagueIds.length === 0) return DEFAULT_API_FOOTBALL_COMPETITIONS;
  const uniqueIds = [...new Set(configuredLeagueIds)];
  return uniqueIds.map(
    (leagueId): ApiFootballCompetitionDefinition =>
      BY_LEAGUE_ID.get(leagueId) ?? {
        leagueId,
        code: `API-FOOTBALL-${leagueId}`,
        names: { en: `League ${leagueId}` },
        type: 'LEAGUE',
        countryCode: null,
        isNationalTeams: false,
      },
  );
}

/**
 * Computes the European-style July-to-June season window containing `now` (e.g. `2026-27`).
 */
export function buildSeasonWindowForDate(now: Date): ProviderCompetition['season'] {
  const year = now.getUTCFullYear();
  const month = now.getUTCMonth(); // 0-based: July is 6
  const startYear = month >= 6 ? year : year - 1;
  const endYear = startYear + 1;
  return {
    label: `${startYear}-${String(endYear).slice(-2)}`,
    startsOn: new Date(Date.UTC(startYear, 6, 1)),
    endsOn: new Date(Date.UTC(endYear, 5, 30)),
  };
}

export function buildProviderCompetition(definition: ApiFootballCompetitionDefinition, now: Date): ProviderCompetition {
  return {
    code: definition.code,
    names: definition.names,
    type: definition.type,
    countryCode: definition.countryCode,
    isNationalTeams: definition.isNationalTeams,
    emblemUrl: `https://media.api-sports.io/football/leagues/${definition.leagueId}.png`,
    season: buildSeasonWindowForDate(now),
  };
}
