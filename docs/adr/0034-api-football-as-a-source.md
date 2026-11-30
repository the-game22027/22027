# ADR-0034: API-Football as an optional provider and a knowledge-base source

- **Status:** Partly superseded (2026-11-30). The operational provider (first bullet of the Decision) is built and stays optional and off. The knowledge-base source (second bullet) is **on hold**: the product owner decided on 2026-11-30 that no API-Football data is used for now, so nothing in `data/` fetches from it and `RADAR` facts come from our own sources and curated tables (08 §22.4). Reopen only on the product owner's word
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
