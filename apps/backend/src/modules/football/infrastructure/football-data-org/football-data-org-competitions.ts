import type { LocalizedNames } from '../../domain/localized-names';

export interface FootballDataOrgCompetitionDefinition {
  /** football-data.org competition code, e.g. `PL`. */
  readonly sourceCode: string;
  /** Our competition code, the same one API-Football and the mock use. */
  readonly code: string;
  readonly names: LocalizedNames;
  readonly type: 'LEAGUE' | 'CUP';
  readonly countryCode: string | null;
}

/** The free-plan competitions that match our catalog. Keeping the list static costs no API calls. */
export const FOOTBALL_DATA_ORG_COMPETITIONS: readonly FootballDataOrgCompetitionDefinition[] = [
  {
    sourceCode: 'PL',
    code: 'ENG-PL',
    names: { en: 'Premier League', ar: 'الدوري الإنجليزي الممتاز' },
    type: 'LEAGUE',
    countryCode: 'GB',
  },
  {
    sourceCode: 'PD',
    code: 'ESP-LL',
    names: { en: 'La Liga', ar: 'الدوري الإسباني' },
    type: 'LEAGUE',
    countryCode: 'ES',
  },
  {
    sourceCode: 'SA',
    code: 'ITA-SA',
    names: { en: 'Serie A', ar: 'الدوري الإيطالي' },
    type: 'LEAGUE',
    countryCode: 'IT',
  },
  {
    sourceCode: 'BL1',
    code: 'GER-BL',
    names: { en: 'Bundesliga', ar: 'الدوري الألماني' },
    type: 'LEAGUE',
    countryCode: 'DE',
  },
  {
    sourceCode: 'FL1',
    code: 'FRA-L1',
    names: { en: 'Ligue 1', ar: 'الدوري الفرنسي' },
    type: 'LEAGUE',
    countryCode: 'FR',
  },
  {
    sourceCode: 'CL',
    code: 'UEFA-CL',
    names: { en: 'UEFA Champions League', ar: 'دوري أبطال أوروبا' },
    type: 'CUP',
    countryCode: null,
  },
];
