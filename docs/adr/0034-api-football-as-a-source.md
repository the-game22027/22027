# ADR-0034: API-Football as an optional provider and a knowledge-base source

- **Status:** Accepted again (2026-12-11, product owner). It was partly on hold from 2026-11-30 (no API-Football data in `data/`); that hold is lifted. API-Football is now the main licensed source of football facts and live data (DEC-109), with the written licence recorded below. The original text stays for history
- **Date:** 2026-11-30
- **Related:** DEC-27, DEC-45, DEC-66, DEC-93; `07-football-data-and-questions.md` §2.3, §5.10 (N12/N13 slice); `08-battle-games.md` §22.4; ADR-0005 (separate knowledge database), ADR-0022 (claims with sources)

## Context
Two needs point at the same paid-later source, API-Football v3 (`v3.football.api-sports.io`):

1. **Operational data.** Predictions and MOTM need real fixtures, results and lineups (DEC-27, DEC-45). The mock provider is the only one today.
2. **Honours for `RADAR`.** The radar compares Champions League titles per player (08 §22.2). Our finals with lineups start in 2012-13 (Transfermarkt), so every older career has an unknown count, and the player cannot be dealt. API-Football's `/trophies?player=` lists a player's titles.

The product owner has a free API-Football key and plans a paid plan later. Measured on 2026-11-29 with that key: 100 requests a day; `fixtures?date=` only for yesterday, today and tomorrow; `league` + `season` only for 2022–2024; `next=` refused; events, lineups, squads (with photo URLs) and team and league logos work. The product owner reports that API-Football allows any use of the data; that answer is not in writing yet.

## Decision
- **Operational provider, optional:** `ApiFootballProvider` implements `FootballDataProvider` (07 §2.1) behind `FOOTBALL_PROVIDER=api-football`. `mock` stays the default, so development never needs a key (CLAUDE.md §2.3). The adapter asks only for the dates its plan allows (config), and treats a plan refusal as a clear error, never a retry loop.
- **Knowledge-base source, offline (ON HOLD, see Status):** the pipeline would gain a source `api_football` (`data/config/sources.toml`). It fetches `/trophies` per player only where our own data leaves a gap, caches every reply on disk, never repeats a request, and stops at a request budget per run. Its facts enter as claims with source and licence (ADR-0022) and are linked to Wikidata entities through `kb link`, like every other source.
- **Our data first:** a fact we hold from finals with lineups wins over API-Football; API-Football fills only what we cannot derive. A count we cannot trust stays null.
- **Never on the gameplay path:** battles read the bundle (`player_facts`, `player_profiles`), never the API (CLAUDE.md §2.5).

## Consequences
+ One adapter serves predictions, MOTM candidates and, offline, the honours that make `RADAR` possible for older players.
+ The free plan is enough to start: a few hundred trophy lookups a week fill the gap slowly; a paid month fills it at once.
+ Team logos (`crestUrl`) and player photos become available to the app later, through the provider.
− A paid plan is needed for live predictions (60 days ahead). Until then the mock provider stays the production fallback.
− The licence must be confirmed in writing before launch (DEC-27, DEC-66). Every API-Football claim carries its source, so it can be dropped if the answer changes.
− One more source to link: API-Football names are short English forms ("K. Darlow"); linking needs review files, and Arabic names still come from Wikidata and our overrides.

## Update 2026-12-11: hold lifted, written licence (DEC-109)
- **Decision:** the knowledge-base source `api_football` is built, not on hold. API-Football (Ultra plan: 75,000 requests a day, 450 a minute) is the main source for fixtures, lineups, events, player statistics, trophies, transfers and squads. Free legal sources that help stay (Wikidata, Fjelstul, curated tables). The scraped Transfermarkt datasets and football-data.org are development-only and leave before launch (DEC-66, DEC-109).
- **Written licence (API-Sports support):** responses may be stored in a private database and used to generate trivia for a commercial app, with no extra licence and no attribution. Raw data may not be redistributed or resold. Stored raw data, backups included, is deleted within 30 days after the subscription ends. Generated content may stay indefinitely if it does not contain or allow reconstruction of raw API data.
- **Not guaranteed by the provider:** coverage and completeness of lineups, events, ratings, trophies and transfers; no trial or refund was offered. Coverage flags per league and season come from `/leagues`; on 2026-12-10 they claimed lineups and events from 2010 for the top five leagues, from 2011 for the Champions League, from 2010 for the World Cup, and player statistics from 2014/15 (2022 for the Egyptian league).
- **Consequences for the design:** (1) raw responses live in their own schema and every claim carries `source = api_football`, so one command purges them and rebuilds the derived tables; (2) questions and bundles hold only what a question needs, never a full copy of a match or a player table; whether full lineup cards (FORGED, LINEUP) and player fact tables count as reconstruction is an open question to ask support before they ship; (3) while the app serves live matches the subscription must stay active; (4) the first paid month is also the measurement: `kb apifootball:measure` counts the questions each game can really get.
