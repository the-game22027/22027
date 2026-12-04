# ADR-0036: football-data.org as the development match source

- **Status:** Accepted
- **Date:** 2026-12-03
- **Related:** ADR-0034 (API-Football), DEC-27, `07-football-data-and-questions.md` §2.1; CLAUDE.md §2.3-2.4

## Context
The API-Football free plan only answers for yesterday, today and tomorrow, so a development database fed by it has almost no upcoming matches, and the matches tab looks empty (2026-12-03). Production will use API-Football on a paid plan (ADR-0034).

## Decision
- A second optional adapter, `FootballDataOrgProvider`, implements `FootballDataProvider` behind `FOOTBALL_PROVIDER=football-data-org` and `FOOTBALL_DATA_ORG_KEY`. **Development only**; production sets `api-football`.
- It asks the free plan of football-data.org once per competition for the whole date range (`/competitions/{code}/matches?dateFrom&dateTo`): 60 days ahead in one call. It covers the top-5 leagues and the Champions League, mapped to our competition codes.
- The free plan allows 10 calls a minute, so the client spaces calls (`FOOTBALL_DATA_ORG_MIN_REQUEST_INTERVAL_MS`, default 6.5 s). A refused key (401/403) is non-retryable; a failing competition is skipped for that sync.
- No lineups on the free plan: `getSquads` returns nothing. Match end times are estimated, like API-Football's (DEC-27).
- Provider names are separate (`football-data-org`), so refs never collide, but competition codes are shared: switch providers on a fresh database, as with API-Football.

## Consequences
+ A development database has live, upcoming and finished matches without a paid plan.
− Free-plan scores can lag; a few competitions only; no squads, so MOTM candidates need the mock provider in development.
