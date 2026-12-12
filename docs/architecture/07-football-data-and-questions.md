# 07 — Football Data, Knowledge Database, Question Generation

## 1. Two different kinds of football data

| | Operational football data | Football knowledge data |
|---|---|---|
| Purpose | Predictions, MOTM, fixtures UI | Trivia questions |
| Freshness | Minutes (match status, results) | Days to months (history) |
| Volume | Small (current seasons) | Large (all history, hundreds of thousands of players) |
| Owner | `football` module (app DB) | Python pipeline (`football_kb` DB) |
| Source now | **Mock provider** (Confirmed) | Free licensed datasets (research context) |

Mixing them in one schema would couple a fast-changing operational model to a large, slowly curated knowledge graph. They are kept separate and linked only by optional external ids (`external_refs.wikidata`).

## 2. Operational data: mock first, real later

### 2.1 Provider port

```ts
// football/application/ports/football-data-provider.ts (shape, not final code)
interface FootballDataProvider {
  listCompetitions(): Promise<ProviderCompetition[]>;
  listFixtures(range: { from: Date; to: Date }): Promise<ProviderMatch[]>;
  getMatch(providerMatchId: string): Promise<ProviderMatch>;
  getSquads(providerMatchId: string): Promise<ProviderSquadPlayer[]>;
}
```

`football` applies provider data through `ApplyProviderMatchUpdate`, which handles idempotency (`provider`, `provider_match_id`), out-of-order updates (`provider_updated_at`), optimistic locking (`version`), and emits the lifecycle events. The rest of the system never knows which provider is plugged in.

### 2.2 Mock provider (MVP)

- Seed JSON in `apps/backend/prisma/seed/football/`: the 5 leagues + national-team competitions (World Cup qualifiers, friendlies), one current season, teams with AR/EN names, squads (~25 players per team), and fixtures spread around "today" (past, live window, future) generated relative to the seed date.
- `MockFootballProvider` reads the seed. The simulation state is the `matches` row itself: seed updates carry a fixed `updatedAt`, so a later sync can never overwrite a newer simulator update.
- The schedule is generated from an **anchor**: the start of the first `provider_sync_runs` row for `mock`. A moving anchor would shift every kickoff on each sync.
- The seed is deliberately small: 6 clubs per league and 8 national teams, enough for every workflow. Players are fictional, 25 per team, combined from name lists; a matchday squad is 18 (11 starters, 7 substitutes).
- **Simulator CLI** (`nest-commander`): `mock:kickoff <matchId>`, `mock:score <matchId> 2-1`, `mock:finish <matchId> [score]`, `mock:postpone`, `mock:reschedule <matchId> <iso>`, `mock:cancel`, `mock:abandon`, `mock:correct-result <matchId> <score>`, `mock:correct-end-time <matchId> <iso>`, `mock:scenario <name>`, and `mock:run-day --speed 60x` (plays a matchday in accelerated time). This makes every workflow and edge case testable without any external API.
  - Every command goes through `ApplyProviderMatchUpdate`, so it obeys the state machine and publishes the same events as a provider. The commands exist only outside production and refuse matches from any other provider.
  - A matchday is every `SCHEDULED` mock match within 24 hours of the earliest one. Goals are derived from the match id, so a day replays the same way. `mock:scenario` uses the next scheduled match.
  - Simulated `started_at` and `ended_at` are the real current time, so windows that start at the match end (MOTM) open right away. `kickoff_at` keeps its scheduled value: a match can be `FINISHED` with a future `kickoff_at`, and predictions are closed by its status.

### 2.3 Real providers later (free first)

| Need | Free candidate | Gap |
|---|---|---|
| Fixtures + results, top-5 leagues | openfootball (CC0; includes current seasons; community-updated, not live) | Delay of hours/days; no live status |
| International results | martj42/international_results (CC0) | Not live |
| Live status, minute-level results | No reliable free + commercially licensed option found | Needs a paid API or accepting delayed results |
| **Match squads/lineups for MOTM** | Not available free and timely (risk K-02) | Paid live provider, or candidates = current club squads from Wikidata (lower quality) |

Decision DEC-27 covers the production source. The architecture only needs a new `FootballDataProvider` adapter.

**Optional adapter: `ApiFootballProvider` (`FOOTBALL_PROVIDER=api-football`).** Plugs API-Football v3 (`https://v3.football.api-sports.io`, `x-apisports-key`) behind `FootballDataProvider` while keeping `mock` as the zero-budget default. It requests `/fixtures?date=YYYY-MM-DD` (one call per day across all configured leagues) and fetches `/fixtures/lineups` only for `LIVE`/`FINISHED` matches.

Free plan, measured 2026-11-29: 100 requests per day; `fixtures?date=` works only for yesterday, today and tomorrow; `league` + `season` works only for seasons 2022–2024; `next=` is refused; events, lineups, squads and logos work. A refused call still answers HTTP 200 with an `errors.plan` message, so the adapter reads that envelope.

**Switch the provider on a fresh database.** The adapter uses the same competition codes as the mock (`ENG-PL`, `ESP-LL`, ...). Switching `FOOTBALL_PROVIDER` on a database that already holds mock data mixes mock and real matches in one competition.

How the adapter keeps inside those limits:

- **Allowed window.** It asks only for dates inside `[today − API_FOOTBALL_ALLOWED_PAST_DAYS, today + API_FOOTBALL_ALLOWED_FUTURE_DAYS]` (default 1 and 1, so at most 3 fixtures calls per sync) and inside `API_FOOTBALL_MAX_DAYS_PER_SYNC`. A paid plan raises the two window settings. When the sync asks for a wider range (`FOOTBALL_SYNC_PAST_DAYS`/`FOOTBALL_SYNC_FUTURE_DAYS`), it logs one warning per sync and fetches only the allowed days.
- **Plan error.** An `errors.plan` reply raises `NonRetryableFootballProviderError`: the fixture sync stops at once with one warning, and the sync processor turns it into BullMQ's `UnrecoverableError`, so the job is not retried. For lineups, one plan error stops the lineup calls for the rest of that sync and the sync continues without squads.
- **Lineup cap.** At most `API_FOOTBALL_MAX_SQUAD_REQUESTS_PER_SYNC` lineup calls per sync.
- **Estimated match end.** The free plan gives no exact match end, so the adapter sets `ended_at` to the kickoff plus 110 minutes (regular time), 140 (extra time) or 150 (penalties). The MOTM voting window opens from that estimate, not from a real final whistle. `TODO(DEC-27)` marks the constants in `api-football-mapper.ts`.
- **Quota header.** The client logs a warning when `x-ratelimit-requests-remaining` drops to 10 or less.

## 3. Knowledge database placement (Recommended: separate logical database)

| Option | Pros | Cons |
|---|---|---|
| A. Inside the app database, same schema | One connection, simple joins | Large batch writes compete with gameplay; migrations mix two lifecycles; Prisma schema bloats with pipeline tables |
| **B. Separate logical database `football_kb` on the same Postgres server** | Isolation of lifecycle and migrations; zero extra cost; still one server to run | No cross-database joins (not needed: the interface is the question bundle) |
| C. Separate service now | Strong isolation | Operational cost and complexity with no benefit yet |

**Choose B** (ADR-0005). In local dev both databases live in the same Postgres container (init script creates `football_kb`). The Python pipeline owns `football_kb` migrations (plain SQL files or Alembic). The app never connects to `football_kb`.

## 4. Knowledge database design (Python-owned)

Layered schemas inside `football_kb` (from the research report):

| Schema | Content |
|---|---|
| `raw` | Downloaded files/manifests: source, version (git SHA / dump date), checksum, path |
| `staging` | Per-source normalized rows, rebuilt per dataset version |
| `core` | `entity` (player, club, national team, competition, season...), `entity_alias`, `external_id` crosswalk, `claim` (every assertion with source + method), `fact` (resolved claims with `status`, `confidence`, `licenses`, `as_of`, `volatile`) |
| `projection` | Typed tables built from facts: matches, goals, career spells, honours, records |
| `quiz` | Question candidates, validation results, generation runs, bundle manifests |

Provenance per fact (Confirmed requirement): source, source identifier, license, confidence, validation status, import time, relevant timestamps (`as_of`, `valid_until`), canonical entity references. **Only `VERIFIED` facts** (or single-source facts from tier-1 structured datasets, if the reviewer approves) are eligible for questions.

Initial sources (research context, licence review pending before commercial launch): Wikidata (CC0), openfootball (CC0), martj42/international_results (CC0), Fjelstul World Cup + English Football (CC BY-SA 4.0, GitHub copies only), engsoccerdata (GPL ≥ 2), Wikipedia (CC BY-SA 4.0, for LLM-extracted long-tail facts that need corroboration). Avoid: StatsBomb open data (non-commercial), football-data.co.uk (no commercial/AI use), FBref. **Update 2026-11-18:** D.3 loads more sources, the Transfermarkt datasets among them, with licences pending in DEC-66 (§5.10, ADR-0022).

### 4.1 Careers and names for the game types (ADR-0015)

`CAREER`, `GRID` and `WHO_IS_PLAYER` need "player P played for club C from year X to year Y", and every answer entity needs an Arabic name. Our local openfootball copy (`~/football-data/players`) has about 32,000 players with position, birth date and country, but **no career history**. **Wikidata (CC0)** is the source: property `P54` (member of sports team) with `P580` / `P582` (start / end time) qualifiers, Arabic and English labels, and aliases.

**Data check, 2026-11-10** (live Wikidata query service, 20 big European clubs):

| Check | Result |
|---|---|
| Distinct players across the 20 clubs | 17,035 |
| Club × club pairs with ≥ 3 shared players (grid cells) | 183 of 190 (96%); median 10 |
| Club × nationality pairs (11 countries) with ≥ 3 players | 171 of 220 (78%) |
| Club spells with a start date (players of Real Madrid, all their clubs) | 6,904 of 7,496 (92%); with an end date 87% |
| Arabic label, players in ≥ 3 of the 20 clubs / ≥ 2 / any | 92% / 79% / 61% |

Conclusions: `GRID` is feasible with club and nationality criteria (the pipeline picks boards whose 9 cells all reach `minAnswersPerCell`). `CAREER` is feasible: 92% of spells can be ordered by date. **Arabic names are the gap:** the pipeline must fill missing Arabic labels (transliteration proposals, human-reviewed) for every entity that can be an answer, and only entities with both names enter the catalog.

**Trap found during the check:** the "truthy" shortcut `wdt:P54` returns only the best-ranked statements. When a player's current club is marked *preferred*, all former clubs disappear (Cristiano Ronaldo vanished from Real Madrid × Juventus). Always read full statements: `p:P54/ps:P54` with qualifiers `pq:P580`, `pq:P582`. Youth and reserve teams are separate Wikidata items and are filtered out by type.

### 4.2 D.1: Wikidata slice (first implementation)

The first slice is deliberately smaller than the full layered model in §4. It stores Wikidata statements directly, with the statement id as provenance. Multi-source claims and fact resolution are added when a second source is loaded.

**Scope** (`data/config/scope.toml`; a tiny `scope.dev.toml` for fast runs):
- Leagues by Wikidata id: Premier League `Q9448`, La Liga `Q324867`, Serie A `Q15804`, Bundesliga `Q82595`, Ligue 1 `Q13394`, Primeira Liga `Q182994`, Eredivisie `Q167541`, Saudi Pro League `Q255633`, Egyptian Premier League `Q680619`. Every club whose `P118` is one of them and whose `P31` is association football club (`Q476028`).
- Players: everyone with a `P54` statement for one of those clubs, at any time. **Kept:** players with at least `minPlayerSitelinks` Wikipedia articles, a popularity proxy that drops 1920s squad fillers.
- Each kept player's **full** career (`p:P54`), every team on it, and their nationality (`P1532`, country for sport, falling back to `P27`).

**Team filter.** A spell is kept only when its team is a senior club. Wikidata types are not reliable for this: "Sporting C.P. Youth and Academy" is typed as a regular club, and the senior Portugal team and Portugal U-17 share the same type. So:
- National teams are dropped from careers. Nationality comes from `P1532` / `P27`.
- Clubs are dropped when one of their `P31` is in `excludedTeamClasses` (reserve team, youth team...), or when their English label matches `excludedTeamLabelPattern` (`youth`, `academy`, `reserves`, `under-NN`, `U-NN`, `B`, `II`, `Castilla`, `Primavera`, `Next Gen`...). Both live in the scope config, with tests.

**Spells:**
- Years only: Wikidata dates here are year precision.
- Childhood clubs are dropped by age: a spell that ended before `min_senior_age` (17) is removed. Wikidata lists them as normal clubs (Ronaldo at CF Andorinha, aged 7 to 10) and their names give nothing away. Clubs left with no spell leave the knowledge base.
- A spell without a start year is dropped from the ordered career, but still counts for grid membership.
- Consecutive spells at the same club are merged.
- Loans are kept as their own spells; `P1642` (acquisition transaction) "loan" sets `loan = true` when present.

**Names:**
- Labels and aliases in `en` and `ar` for every kept player and every team on their careers.
- Reviewed overrides in `data/kb_overrides/names.csv` (`external_ref, locale, name, kind = LABEL | ALIAS, reviewed_by`) are applied on top. Overrides fill gaps; Wikidata is never edited from here.
- `names:missing` writes the catalog entities without an Arabic label to a CSV for review.
- **Only entities with both an English and an Arabic name enter the catalog.**

**Tables** (`football_kb`, plain SQL migrations in `data/kb_migrations/`):
- `raw.sparql_cache`: query text hash → response. Re-runs are offline and reproducible; `--refresh` refetches.
- `core.entity`: `external_ref`, kind, sitelinks, birth year.
- `core.entity_name`: `external_ref`, locale, name, `LABEL` or `ALIAS`, source.
- `core.career_spell`: player, team, from and to year, loan, statement id.
- `core.player_country`.

**Commands** (from `data/`):
- `python -m kb migrate`
- `python -m kb ingest --scope config/scope.toml`
- `python -m kb names:missing --locale ar`
- `python -m kb catalog --out <bundle dir>`

The catalog command writes `catalog.jsonl` (§5.4) with normalized search forms (§5.7).

**First full run, 2026-11-10** (`scope.toml`, 9 leagues):

| Measure | Result |
|---|---|
| Clubs in the 9 leagues | 205 |
| Players found / kept (≥ 8 sitelinks) | 53,659 / 21,611 |
| Senior clubs on those careers | 8,090 (2026-11-11: two countries that Wikidata lists as teams, Brazil and India, are now excluded) |
| Career spells | 144,508 |
| Arabic label: players / clubs / countries | 85% / 51% / 99% |
| Arabic label, 2,000 most famous players | 100% |
| Catalog entities with both names | 22,645 (6.3 MB, 1.2 MB gzip) |
| Entities missing an Arabic name | 7,180 (mostly small clubs), listed by `names:missing` |
| First download / rebuild from cache | about 40 min / about 3 min |

**Etiquette:**
- One query at a time, a descriptive `User-Agent`, and exponential backoff on `429` and `5xx`.
- Per-club and batched queries (`VALUES` blocks of a few hundred ids), because a single big query hits the 60-second timeout.

Attribution: CC BY-SA sources require attribution. The app needs a "Data sources & licences" screen, and question provenance keeps `license_flags` so attribution can be shown or CC BY-SA content filtered out if counsel advises.

## 5. Question generation pipeline (offline, zero budget)

```mermaid
flowchart TD
  F[Verified facts in football_kb.core] --> S[Fact selection\nweighted against usage]
  S --> T[Stage 1: SQL templates\ncanonical EN + AR text,\nanswer + distractors from DB]
  T --> L{Stage 2: LLM phrasing\nenabled?}
  L -- no --> V
  L -- yes --> O[Ollama local model\nparaphrase + explanation only]
  O --> G[Guardrails: compare with template output]
  G -- fail --> T2[Fall back to template text]
  G -- pass --> V
  T2 --> V[Stage 3: deterministic validation]
  V --> D[Duplicate detection\nexact key, optional local embeddings]
  D --> H[Human review sample\nmandatory for Arabic]
  H --> B[Versioned JSONL bundle]
  B --> I[App: questions:import → DRAFT/APPROVED]
  I --> P[Publish → PUBLISHED]
```

### 5.1 Stage 1: SQL templates (primary)

- Each template = a SQL query over `projection` tables + bilingual text patterns + a distractor strategy. Examples: competition winner by season, club of a player in a season, competition top scorer, tournament winner (national teams), host country, final score.
- **Distractors come from the database**, never from the LLM: same-type entities near the answer (same competition/era/popularity) that are **provably not correct** for the question (the generator excludes every entity satisfying the question predicate).
- Template text is written by a human once per template in EN and AR, so the baseline Arabic quality does not depend on a small model.

### 5.2 Stage 2: local LLM (optional enhancement)

- Ollama runs locally (`OLLAMA_HOST`, `OLLAMA_MODEL` configurable). Start by evaluating a 7–8B multilingual instruct model on your hardware; fall back to a 3–4B model if RAM is limited. Measure Arabic quality on a fixed review set before adopting a model. This is a recommendation to evaluate, not a verified benchmark.
- The model receives the facts + template output and may only produce: alternative question wording (EN/AR), explanation text, difficulty hint. It never chooses the answer or the options.
- Guardrails (deterministic, after generation): options and correct answer unchanged; every entity name and number in the output appears in the input facts (no invented years or scores); the AR text is in Arabic script and the EN text in Latin script; length bounds; the answer text does not appear in the question. On failure, use the template text.
- Throughput is irrelevant to gameplay because this runs offline (overnight batch on a dev machine is fine).

### 5.3 Stage 3: validation (deterministic)

| Check | Rule |
|---|---|
| Correct answer | Equals the fact object; fact status eligible |
| Option correctness | Exactly one option satisfies the question predicate (re-queried against facts) |
| Answer uniqueness | Distinct options, same entity type |
| Question validity | Required locales present; length limits; no time-relative words ("current", "so far") unless `valid_until` is set |
| Provenance | Fact ids, sources, licences, KB version attached |
| Duplicates | Exact: `external_key = template + answer fact key + angle`. Semantic (optional): local embeddings (e.g., a multilingual sentence-embedding model via Ollama or sentence-transformers), cosine threshold within the same answer entity |
| Human review | Stratified sample per bundle (e.g., 200 questions), 100% of new templates' first outputs, Arabic reviewed by a native speaker |

### 5.4 Bundle format (contract between pipeline and app)

A bundle is a directory `data/bundles/<bundleVersion>/` with two files:

- `manifest.json`: `bundleVersion` (unique, never reused), `kbVersion`, `generatorVersion`, `questionCount`, `checksum` (`sha256:<hex>` of the exact bytes of `questions.jsonl`), and `categories`, the categories the questions use: `[{ "slug": "world-cup", "names": { "en": "World Cup", "ar": "كأس العالم" } }]`.
- `questions.jsonl`: one JSON object per line, shaped like this:

```json
{
  "externalKey": "wc_winner_by_year:<kb-fact-key>:winner",
  "type": "SINGLE_CHOICE",
  "category": "world-cup",
  "difficulty": 2,
  "locales": {
    "en": { "text": "Which country won the 2010 FIFA World Cup?", "explanation": "Spain beat the Netherlands 1-0 after extra time." },
    "ar": { "text": "أي منتخب فاز بكأس العالم 2010؟", "explanation": "فازت إسبانيا على هولندا 1-0 بعد الوقت الإضافي." }
  },
  "options": [
    { "position": 1, "isCorrect": true,  "entityRef": "wikidata:<spain-nt-qid>", "locales": { "en": "Spain", "ar": "إسبانيا" } },
    { "position": 2, "isCorrect": false, "entityRef": "wikidata:<netherlands-nt-qid>", "locales": { "en": "Netherlands", "ar": "هولندا" } },
    { "position": 3, "isCorrect": false, "entityRef": "wikidata:<germany-nt-qid>", "locales": { "en": "Germany", "ar": "ألمانيا" } },
    { "position": 4, "isCorrect": false, "entityRef": "wikidata:<uruguay-nt-qid>", "locales": { "en": "Uruguay", "ar": "الأوروغواي" } }
  ],
  "provenance": { "facts": ["fact:9f2..."], "sources": ["fjelstul_wc", "wikidata"], "licenses": ["CC0-1.0", "CC-BY-SA-4.0"], "kbVersion": "2026-11-07" },
  "validUntil": null,
  "humanReviewed": { "en": true, "ar": true }
}
```

**Game content (ADR-0015, from P5.2).** A bundle also carries the answer catalog and game content. `SINGLE_CHOICE` lines above stay valid for import but no game serves them.

- `catalog.jsonl` (new file, listed in the manifest with its own checksum `catalogChecksum`): one entity per line.

```json
{ "externalRef": "wikidata:Q11571", "kind": "PLAYER", "names": { "en": "Cristiano Ronaldo", "ar": "كريستيانو رونالدو" },
  "aliases": { "en": ["CR7", "Ronaldo"], "ar": ["رونالدو", "كريستيانو"] }, "popularity": 412,
  "nameWords": [{ "form": "كريستيانو", "sharedBy": 1 }, { "form": "رونالدو", "sharedBy": 2 }, { "form": "cristiano", "sharedBy": 1 }, { "form": "ronaldo", "sharedBy": 2 }] }
```

  The pipeline adds the `normalized` form of every name and alias (§5.7) in a derived field, so the app never re-implements normalization for stored names.
  `logoUrl` (optional, from `dev-0027`): the crest of a `CLUB` or the flag of a `NATIONAL_TEAM` or `COUNTRY`, as an `https` Commons thumbnail or override URL (§5.11). The server sends it with the entity's `EntityRef`; no other kind carries one.
- `questions.jsonl` lines get `"type": "GAME"` and a `gameType`; answers point at catalog entities by `externalRef`:

```json
{ "externalKey": "career:wikidata:Q11571", "type": "GAME", "gameType": "CAREER", "category": "players", "difficulty": 1,
  "content": { "player": "wikidata:Q11571", "spells": [
    { "club": "wikidata:Q75729", "fromYear": 2002, "toYear": 2003, "loan": false },
    { "club": "wikidata:Q18656", "fromYear": 2003, "toYear": 2009, "loan": false } ] },
  "answers": [{ "slot": 0, "entities": ["wikidata:Q11571"] }],
  "provenance": { "facts": ["…"], "sources": ["wikidata"], "licenses": ["CC0-1.0"], "kbVersion": "…" },
  "validUntil": null, "humanReviewed": { "en": true, "ar": true } }

{ "externalKey": "buzzer:wc_winner_by_year:<fact>", "type": "GAME", "gameType": "BUZZER", "category": "world-cup", "difficulty": 2,
  "content": { "answerKind": "NATIONAL_TEAM",
    "steps": { "en": ["Which country", "won the", "2010", "FIFA World Cup?"],
               "ar": ["أي منتخب", "فاز", "بكأس العالم", "2010؟"] } },
  "answers": [{ "slot": 0, "entities": ["wikidata:<spain-nt-qid>"] }], "…": "…" }
```

- `links.jsonl` and `link-matches.jsonl` (N8 `ONE_TWO`, optional, each listed in the manifest with its own checksum `linksChecksum`, `linkMatchesChecksum`): the link graph between catalog entities (`08` §15.4). One link per line, written once, with its evidence match:

```json
{ "from": "wikidata:Q<ramos>", "type": "SCORED_IN_SAME_MATCH", "to": "wikidata:Q<godin>", "match": "champions-league:2013-14:FINAL:Q8682-Q8701" }
{ "key": "champions-league:2013-14:FINAL:Q8682-Q8701", "evidence": { "en": "2014 Champions League final, Real Madrid 4–1 Atlético Madrid", "ar": "نهائي دوري أبطال أوروبا 2014، ريال مدريد 4–1 أتلتيكو مدريد" } }
```

  Symmetric types (`FACED_IN_FINAL`, `FACED_IN_KNOCKOUT`, `SCORED_IN_SAME_MATCH`) are written with `from` < `to`; `ASSISTED` goes from the assist provider to the scorer, `SCORED_AGAINST` from the player to the club. A bundle with a graph replaces the app's whole graph (`08` §15.8).
- `press-cards.jsonl` and `player-facts.jsonl` (N10 `HIGH_PRESS`, optional, written together, each listed in the manifest with a count and its own checksum: `pressCardCount`, `pressCardsChecksum`, `playerFactCount`, `playerFactsChecksum`; `08` §20.5, ADR-0027). One constraint card per line, then one catalog player per line with the cards that are true for them and the evidence of each, in both locales:

```json
{ "cardId": "origin:country:Q79", "group": "ORIGIN", "parentCardId": "origin:continent:africa", "entityRef": "wikidata:Q79", "labels": { "en": "Egypt", "ar": "مصر" } }
{ "cardId": "club:Q8682", "group": "CLUB", "parentCardId": null, "entityRef": "wikidata:Q8682", "labels": { "en": "Played for Real Madrid", "ar": "لعب في ريال مدريد" } }
{ "externalRef": "wikidata:Q<bale>", "eligible": true, "cards": ["club:Q8682", "era:1985-1990", "league:la-liga", "league:premier-league", "pos:FWD"],
  "evidence": { "club:Q8682": { "en": "Real Madrid 2013–2022", "ar": "ريال مدريد 2013–2022" }, "era:1985-1990": { "en": "Born 1989", "ar": "مواليد 1989" }, "…": "…" } }
```

  `group` is one of `ORIGIN`, `POSITION`, `ERA`, `CLUB`, `LEAGUE`, `HONOUR`. `parentCardId` is set only on a country card (its continent card). `entityRef` (the club, league, country or competition) is optional; a league or competition ref need not be in the catalog. `cardId` is stable across bundles (`club:<qid>`, `league:<topic slug>`, `honour:<competition key>`, `origin:continent:<slug>`, `origin:country:<qid>`, `pos:<GK|DEF|MID|FWD>`, `era:<window>`), because battle history stores it. `eligible` players (well-known, `--press-min-player-sitelinks`) decide which cards exist and feed the dealer; the others only let a less known name win a proof. A `HIGH_PRESS` round line has `content: { "baseCardId": "club:Q8682" }` and `answers: []`: its answers are the facts.
- **Radar profiles (N12 `RADAR`, `dev-0017`, `08` §22.4):** each `player-facts.jsonl` line may carry `profile`, the six facts the radar compares; any field is null when we cannot trust it, and a player is radar-eligible only when `eligible` and every field is set:

```json
{ "externalRef": "wikidata:Q615", "eligible": true, "cards": ["…"], "evidence": { "…": "…" },
  "profile": { "nation": "wikidata:Q414", "continent": "south-america", "line": "FWD", "bornYear": 1987, "uclTitles": 4, "worldCupStatus": "CHAMPION", "ballonDor": 8, "topics": ["la-liga", "national-teams"] } }
```

  `nation` is a `COUNTRY` entity of the catalog; `continent` is a slug (`africa`, `asia`, `europe`, `north-america`, `oceania`, `south-america`); `line` is `GK`, `DEF`, `MID` or `FWD`; `worldCupStatus` is `CHAMPION`, `PLAYED` or `NEVER`. `topics` are the topic slugs (§5.9) a `RADAR` pool line of that topic deals from: the leagues of the player's senior clubs and `national-teams` when he played for one (the `CAREER` rule). A `RADAR` round line has `content: { "pool": { "topic": null } }` (or a topic slug) and `answers: []`. Import checks: a known `continent`, `line` and `worldCupStatus`; `uclTitles` and `ballonDor` whole numbers ≥ 0; `bornYear` between 1900 and the bundle year; the `nation` in the catalog; a round's topic has at least one radar-eligible player.
- **`EXCLUSIVE` lists (N13, `08` §23.4):** a round line has the `AUCTION` shape, `content: { "lists": [{ "kind", "title": { "en", "ar" } } ×3] }` with `answers` slots 0..2, each list 8 to 30 names. New `kind`s: `TOURNAMENT_SQUAD`, `HONOUR_WINNERS`, `COMPETITION_COACHES`, next to the `AUCTION` kinds.
- **`SIEGE` boards (N16, `08` §25.6):** a round line has `content: { "size": 5, "cells": [{ "club": { "id": "wikidata:Q8682", "name": { "en", "ar" } }, "kind": "UCL_WINNER" | "BALLON_DOR" | "WORLD_CUP_WINNER" | "LEAGUE_GOALS", "threshold"?: 100, "title": { "en", "ar" } } × size²] }` with `answers` slot `row × size + col` listing every eligible pool player who satisfies that cell's rule.
  `GRID` content holds `rows` and `cols` criteria (`{ "kind": "CLUB", "entity": "wikidata:Q8682" }`) and `answers` has one slot per cell (0..8) with every valid player. `WHO_IS_PLAYER` content holds ordered `clues` with `kind` and `text {en, ar}`.

### 5.5 Import and publish (app side, `question-bank`)

1. `npm run cli -- questions:import data/bundles/<version>` checks the manifest checksum and validates every line again. The app never trusts the pipeline blindly. Any invalid line rejects the whole bundle, and the command lists every problem with its line number. Checks: known fields only; `type` is `SINGLE_CHOICE`; `difficulty` is an integer 1-5; `category` is listed in the manifest; question locales are supported app locales (`ar`, `en`), at least one; 2-6 options with positions 1..n; exactly one correct option (A-05); every option has text in exactly the question's locales, distinct within a locale; non-empty texts within sanity lengths (question 300, explanation 600, option 100 characters); `externalKey` unique in the bundle; `validUntil` an ISO-8601 instant or `null`.
2. The import runs in **one transaction**: the bundle is fully imported or not at all. The same `bundleVersion` again with the same checksum is a no-op; with a different checksum it is rejected (bundle versions are never reused).
3. **Content hash, computed by the app:** SHA-256 of the canonical JSON of what a player sees and what decides correctness (type, category, difficulty, texts, explanations, options with positions, correctness and entity refs, `validUntil`). The pipeline does not send it, so there is one implementation of it. Review flags and provenance are metadata, not content.
4. Upsert by `externalKey`, comparing with its latest version (`key_version`):
   - new key → insert version 1 as `APPROVED` if every locale is `humanReviewed`, else `DRAFT`;
   - same content hash → nothing changes, except that newly reviewed locales are recorded and a `DRAFT` whose locales are now all reviewed becomes `APPROVED` (a review never goes backwards);
   - different content hash and the question was **never published** (`published_at` is null) and is `DRAFT` or `APPROVED` → its content is replaced in place and its status is derived again from the review flags;
   - different content hash otherwise → the old version is `DISABLED` with reason `SUPERSEDED` (if it was not already disabled) and a new row with `key_version + 1` is inserted. A question that could have been served is never changed, so battle history stays true. "Could have been served" is judged by `published_at`, because answer statistics arrive only after a battle ends.
5. `questions:publish <bundleVersion>`: the bundle's `APPROVED` questions → `PUBLISHED` (`08` §5.6). A question belongs to the **last bundle that contained it** (`import_batch_id` moves on import even when nothing else changes), so publishing a new bundle covers the rounds it carried over unchanged.
6. `questions:disable <questionId> --reason <text>` for reported or wrong questions; selection excludes them immediately.

Regeneration = new bundle version. Rollback = disable a batch.

**Game content checks (P5.2), on top of the above:** the catalog is imported first, in the same transaction. **A bundle's catalog is always the whole catalog:** entities are upserted by `externalRef` (aliases replaced), and an active entity missing from it is set `HIDDEN`, never deleted, because battle history points at it. A bundle without `catalog.jsonl` uses the catalog already imported. **`HIGH_PRESS` (N10):** `press-cards.jsonl` and `player-facts.jsonl` come together or not at all, and a bundle with them replaces both tables as a whole, like the link graph (a bundle without them keeps the imported ones). Checks: unique `cardId`s; a known `group`; labels in both locales; `parentCardId` only on an `ORIGIN` card and pointing at an `ORIGIN` card without a parent; every fact player in the catalog as a `PLAYER`; every card of a fact in `press-cards.jsonl`, with evidence for exactly its cards; at most one `ERA` and one `POSITION` card per player; a `HIGH_PRESS` round's `baseCardId` is a stored `CLUB`, `LEAGUE` or `HONOUR` card that at least one eligible player fits (the pipeline's `--press-min-base-pool` makes it 40), and its `answers` are empty. The same `bundleVersion` is a no-op only when both checksums match. Every `externalRef` used by content or answers must be in the catalog, with the right `kind`. `BUZZER`: same number of steps in every locale (2 to 40), and the answer's name does not appear in any step; a `NUMBER` answer carries `answerNumber` and no entities. `CAREER`: at least 2 spells, in date order, and the player is an accepted answer. `WHO_IS_PLAYER`: at least 2 clues, every clue in the same locales. `GRID`: 3 rows, 3 columns, no repeated criterion, every cell has at least one valid player. These are sanity bounds on the data; how many clues, steps or answers a game wants is game config (`minAnswersPerCell` etc., 08 §6), applied when content is selected. `answers` are part of the content hash (they decide correctness).

### 5.6 How many questions the app needs

Battles are the only quiz mode and can be played without limit (ADR-0010), so question volume is a product constraint, not a nice-to-have (risk K-09). A rough sizing rule: `active players' battles per week × roundCount` questions are consumed per player per week, and a player never sees a question twice while unseen ones remain (DEC-44), so a heavy player exhausts a small bank. When that happens the battle engine refills with the questions the players saw longest ago and logs a warning (`Seen questions repeated for <gameType>`). Frequent warnings mean the next bundle is due. Templates over large fact tables (match results, scorers, transfers, trophies) are the cheapest way to scale volume; LLM phrasing adds variety, not volume.

### 5.7 Name normalization (shared by the pipeline and the app)

The server normalizes typed text and the pipeline normalizes names with the same rules, so a typed answer can be compared with the catalog forms (ADR-0021, DEC-55). `nameWords` holds each word of an entity's names (at least 3 letters, normalized) with the number of entities of the same kind that have it (`sharedBy`); the server decides from config which words are distinctive enough to count alone. Rules, applied in order:

1. Unicode NFKC; trim; collapse spaces; lower case.
2. Latin: remove accents (`é → e`, `ü → u`, `ñ → n`); `ß → ss`.
3. Arabic: remove diacritics (tashkeel) and tatweel (`ـ`); `أ إ آ ٱ → ا`; `ة → ه`; `ى → ي`; `ؤ → و`; `ئ → ي`; Arabic-Indic digits → ASCII digits.
4. Matching ignores a leading `ال` on any word, and the word `fc` / `cf` / `club` / `نادي`.

Test vectors (both implementations must pass them):

| Input | Normalized |
|---|---|
| `Álvaro Morata` | `alvaro morata` |
| `أنخيل دي ماريا` | `انخيل دي ماريا` |
| `الأهلي` | `اهلي` (matching form) |
| `كرة` | `كره` |
| `مُحَمَّد صَلاح` | `محمد صلاح` |
| `٢٠١٠` | `2010` |

### 5.9 Topics (ADR-0020, DEC-64; built in P8c)

- **What:** each bundle line gets `topics: string[]`, and the manifest lists every topic once: `{ slug, names: { en, ar } }`. A line may only use listed topics (checked on import, like categories). Bundles without topics stay valid: their rounds only appear under General.
- **The topic list is config,** `data/config/topics.toml` (DEC-64 a): one entry per topic with its slug, en/ar names, and what it matches: a league's Wikidata id, competition refs (`config/competitions.toml`), or `national-teams`. Default list: the 9 leagues of `config/scope.toml` (`premier-league`, `la-liga`, `serie-a`, `bundesliga`, `ligue-1`, `primeira-liga`, `eredivisie`, `saudi-pro-league`, `egyptian-premier-league`), `champions-league`, `world-cup`, `euro`, `afcon`, `copa-america`, `national-teams`. A topic is written to the manifest only when at least one line uses it.
- **Where a club's league comes from:** `kb ingest` already asks Wikidata for the clubs of each scope league (`P118`) and throws the answer away after picking clubs. It now keeps it in a new table `core.club_league (club_ref, league_ref)`. That is the club's league today: a relegated club moves with the next ingest, and a club outside the scope leagues has no league topic (accepted for v1, ADR-0020). Matches already carry their competition (`core.match` → `core.competition`).
- **Tagging rule (DEC-64 c):** a round gets a topic when its **subject** belongs to it. A round about one player or one match takes every topic it touches; a board of many clubs takes a topic only when most of the board is in it, otherwise a 16-club board would be tagged with almost every league and the filter would mean nothing.

| Game | Subject | Topics |
|---|---|---|
| `CAREER`, `WHO_IS_PLAYER`, `IMPOSTER` | the player | the league of every senior club in his career (loans too); `national-teams` when a clue or step uses his national team |
| `BUZZER` | the answer and the clubs or nation the question names | the leagues of those clubs; `national-teams` for a nation |
| `LINEUP`, `THREAD` | the match (the final) | its competition; `national-teams` for a national-team match |
| `VAULT` | its questions' matches | every competition its questions use; `national-teams` when one is a national-team match |
| `ONE_TWO` | the seed player | the seed's club leagues (the rally can leave them: a rally is free by design, 08 §15) |
| `GRID`, `HEX` | the row and column labels (a Grid honour column names none) | a league when at least `--topic-board-share` (default 0.5) of the club labels are in it; `national-teams` when at least that share are nations |
| `MINES`, `AUCTION` | the category (a club, a nation, a competition) | the category club's league, the competition, or `national-teams` |
| `BRIDGE` | the 16 clubs of the board | a league when at least `--topic-board-share` of the clubs are in it |
| `HIGH_PRESS` | the base card | the club's league for a club card, the league for a league card, the competition for an honour card |
| `RADAR` | the pool | the pool's own topic (a `RADAR` line exists per topic, `08` §22.4) |
| `FORGED` | the match | its competition (`08` §26.6) |
| `EXCLUSIVE` | the three lists | as `AUCTION`, for each list; the line gets the tags its lists share |
| `SIEGE` | the clubs of the board | a league when at least `--topic-board-share` of the board's clubs are in it |

- **Counted, not guessed:** `kb bundle` prints rounds per topic × game type × difficulty. A topic with fewer rounds than a battle needs is still written; the app hides it (08 §8, `GET /v1/battle-topics` counts).
- **Not in v1:** league-only boards generated on purpose (a Premier League grid), historic leagues (a club's league in a given season), cups as topics (`fa-cup`, `copa-del-rey`). Each needs only a `topics.toml` entry or a generator option later.

### 5.10 D.3: match data from several sources (ADR-0022, DEC-66, DEC-67)

**Purpose:** the facts the new game types need (DEC-68: finals, scorers, lineups, shootouts, coaches, venues, title counts), and more templates for the existing ones. Approved by the product owner on 2026-11-17/18.

**Scope rules (DEC-67):** matches from 2000 onward; no qualifiers, friendlies or play-offs; every competition has a tier (1 to 3) in `data/config/tiers.toml`. Repeated per-season facts are deduped. Counts are always reported per tier, after resolution and dedupe.

#### Sources

| Source | What we take | Coverage | Licence (DEC-66) | Ids |
|---|---|---|---|---|
| Wikidata (D.1) | entities, careers, en/ar names, other sources' ids | all time | CC0 | the anchor id |
| Transfermarkt datasets (dcaribou, public CSV) | games, events (goals with assists, cards, substitutions, shootouts), lineups (position, shirt number, captain), coaches per game, transfers | club seasons 2012 → 2026-07-06 (frozen) + national teams | labelled CC0, scraped from transfermarkt.com: pending | Transfermarkt ids, stored on Wikidata |
| Fjelstul World Cup DB | men's World Cups: stages, lineups, shirt numbers, goals, bookings, shootouts, awards, coaches | 1930 → 2022 | CC BY-SA 4.0: pending | Wikipedia link per player |
| martj42 international results | every national-team result, scorers, shootouts (AFCON, Asian Cup, Arab Cup included) | 1872 → 2026-10 | to confirm | none (names) |
| openfootball champions-league | UCL fixtures, rounds, results | 2011-12 → 2025-26 | CC0 | none (names) |
| xgabora Club-Football-Match-Data | league results, no players | 2000 → 2026 | MIT repository, but the data comes from football-data.co.uk (no commercial use): pending | none (names) |
| Hand-curated CSVs (`data/kb_overrides/`) | UCL finals 2000–2011 (winner, score, scorers, XI); link and fact overrides | as written | ours | Wikidata ids |

Not used: StatsBomb open data (non-commercial), FBref and SofaScore (scraping forbidden), football-data.co.uk directly.

#### Steps

**D.3a: raw landing.**
- `raw.source_snapshot`: source, file, sha256, downloaded_at, row_count, licence. One row per downloaded file.
- `raw.<source>_<file>`: rows exactly as downloaded. Nothing is cleaned here.
- Download URLs are pinned in `data/config/sources.toml`; files are cached locally (gitignored), so reruns work offline, like `raw.sparql_cache`.

**D.3b: linking, one id per thing (the critical path).**
- `core.entity_xref`: `entity_ref` (Wikidata), `source`, `source_id`, `method` (`WIKIDATA_ID` | `WIKIPEDIA_LINK` | `NAME_REVIEWED`), `reviewed_by`.
- Exact links first: Wikidata stores Transfermarkt ids (`P2446` players, `P7223` clubs and national teams, `P2447` coaches); a Fjelstul player's Wikipedia link resolves to the Wikidata item that owns the article. An outside id held by two Wikidata items is ambiguous: left unlinked and counted.
- Which Transfermarkt ids are linked: every player (lineups, scorers, substitutes, assists), club and national team in a competition listed in `data/config/tiers.toml`. A team that plays in a national-team competition is a `NATIONAL_TEAM`.
- Linked items the D.1 scope did not include become entities, with their en/ar names, birth year and countries. `kb ingest` rebuilds `core.entity` and therefore clears the links; `kb link` runs after it and rebuilds them from the SPARQL cache.
- Name matching only for sources without ids (martj42, openfootball): normalized name (§5.7) plus team and a date inside the player's career. Uncertain candidates go to `.out/link-review.csv`; reviewed rows go to `data/kb_overrides/links.csv`.
- `core.entity.kind` gains `NATIONAL_TEAM`, `COACH` and `COMPETITION` (the app's `AnswerKind` already has them). National-team matches point at `NATIONAL_TEAM` entities, not at countries.
- Fix found on 2026-11-17: some cities are stored as `CLUB` entities; they are removed in this step.
- Fjelstul: men's World Cups 2002–2022 only (tier list in `tiers.toml` plus a check in code). The linked item's type must match (human for players and coaches, men's national team for teams), so a link now pointing at a disambiguation page is refused. A `COACH` link may point at an existing `PLAYER` entity (the same person, e.g. Didier Deschamps); any other kind mismatch is a clash and is skipped. Unlinked ids go to `.out/link-review-fjelstul.csv` with a reason.
- `kb link` always runs Transfermarkt first, then Fjelstul (whatever the `--source` order), so a person who played and coached becomes a `PLAYER` entity, not a `COACH` one. Every unlinked id goes to `.out/link-review-<source>.csv` with a reason (`NOT_ON_WIKIDATA`, `AMBIGUOUS`, `WRONG_TYPE`, `BIRTH_YEAR_MISMATCH`, `KIND_CLASH`, `INVALID_ID`). `LINKED` entities that no source links to any more are removed.
- Target: 95% of tier-1 scorers and lineup players linked. Exact names alone reached 24–80%, depending on the tournament.

**Measured on 2026-11-18 (dev `football_kb`):**

| Source and kind | Tier 1 | Tier 2 |
|---|---|---|
| Transfermarkt players | 94.7% (16,623 / 17,561) | 52.3% (23,092 / 44,111) |
| Transfermarkt clubs | 99.1% (233 / 235) | 42.4% (527 / 1,243) |
| Transfermarkt national teams | 100% (94) | 100% (15) |
| Fjelstul players, World Cups 2002–2022 | 95.1% (3,275 / 3,445) | |
| Fjelstul national teams / coaches | 96.8% (60 / 62) / 99.3% (144 / 145) | |

- 29,732 `LINKED` entities (29,501 players, 109 national teams, 76 coaches, 26 clubs, 20 countries); review: Transfermarkt 22,675 ids (22,622 not on Wikidata, 47 birth-year mismatches, 6 ambiguous), Fjelstul 173 (137 not on Wikidata, 26 wrong type, 10 birth-year mismatches); 0 kind clashes. A rerun from cache takes 9 s and gives identical links. Tier 2 is low because domestic cups bring lower-division players and clubs that have no Transfermarkt id on Wikidata; name matching (with review) covers them later.
- The 137 Fjelstul articles not on Wikidata were renamed since (redirects, which the MediaWiki API can follow exactly); the 26 of the wrong type now point at disambiguation pages (reviewed overrides).
- **Plausibility check:** a link whose two birth years (source and Wikidata) differ by more than one year is refused and goes to `.out/link-review-<source>.csv` with reason `BIRTH_YEAR_MISMATCH`. Review found 47 such Transfermarkt ids, wrong P2446 values on Wikidata (for example a Saudi player's id on another player's item).
- **Catalog:** entities added by linking get `core.entity.origin = 'LINKED'` and stay out of the answer catalog and its `sharedBy` counts until DEC-69 is decided; D.1 entities are `SCOPE`.
- **Follow-ups (not in D.3b yet):** remove cities stored as `CLUB`; link Transfermarkt coaches (names only in games; `P2447`); have `kb link` re-apply reviewed overrides (links and names); follow renamed Wikipedia articles through the MediaWiki redirect API.
- **Gap found:** Wikidata now stores many names once under the language code `mul` instead of `en`, and the name query reads only `en`/`ar`. 459 entities (287 players, 171 clubs, 1 coach) have no English name and drop out of the catalog. Fix: read `mul` as the English fallback.

**D.3c: claims, coverage and resolution (ADR-0022).**
- `core.claim`: source, source row id, snapshot, fact type, fact key, value (`jsonb`), licence. Every source row becomes claims; nothing is overwritten.
- Coverage windows per source and competition live in `sources.toml`. Outside its window a source is silent: missing data is not evidence.
- Match identity across sources: date ±1 day, home team, away team (after linking).
- Each typed fact row gets `status` (`VERIFIED` | `SINGLE_SOURCE` | `CONFLICT`), `sources text[]` and `licenses text[]`. **`CONFLICT` rows never become questions** until an override in `data/kb_overrides/facts.csv` settles them.
- Precedence for provisional values and for trusted single sources:

| Fact type | First | Then | Then |
|---|---|---|---|
| World Cup matches, lineups, goals | Fjelstul | Transfermarkt | martj42 |
| Other national-team results and scorers | martj42 | Transfermarkt | |
| Club matches, events, lineups, coaches | Transfermarkt | openfootball (UCL results) | xgabora (results only) |
| UCL finals 2000–2011 | curated CSV | openfootball | |
| Entities, names, careers | Wikidata | | |

- Totals ("6 World Cups") are never imported; they are computed from atomic facts.

**D.3c/d first slice: matches and results (built 2026-11-18, `python -m kb ingest:matches`, offline, about 6.5 s).**
- **What each source's score means:** Transfermarkt's game row includes extra time and the shootout kicks scored (the 2006 final is stored 6-4), so the kicks are subtracted using its shootout events; extra time counts as played only when an event comes after minute 90. Fjelstul and martj42 scores already include extra time. martj42 names only the shootout winner, and a missing shootout row means unknown, not "no shootout".
- **Identity:** date ±1 day plus both teams; home and away may be swapped only when both claims are at a neutral or host venue (martj42 lists the host nation first).
- **Transfermarkt scores are checked against its own goal events** before they become claims: a row whose total disagrees with the number of goal events (`SCORE_DISAGREES_WITH_EVENTS`, e.g. the 2014 Europa League final stored 4-2 when it was 0-0 and 4-2 on penalties), or that has goals but no goal events (`NO_GOAL_EVENTS`, e.g. awarded results), or an uneven one-off match with a shootout, is refused. Goals are compared per club (Transfermarkt files an own goal under the club that benefits), which also catches awarded results whose total equals the played goals (Union Berlin–Bochum 2024). Refused rows go to `.out/review-transfermarkt-scores.csv` for curation, and a match that another source has but Transfermarkt's row was refused for is marked `rejected_in` and is not usable until reviewed. Club matches usually have one source only, so this is the only cross-check they get.
- **Status and use:** `VERIFIED` (two sources agree), `SINGLE_SOURCE` (one source, and no other source's coverage window includes the match), `CONFLICT`. A single-source match is not usable when a source whose window covers it has no row for it (`missing_from`); a source that has the match but cannot link a team goes to `unlinked_in` and does not block it, but its score is still compared (a disagreement makes the match `CONFLICT`). `shootout_known` tells "no shootout" from "no source says". Transfermarkt windows end at each competition's last row (`latest`). `core.usable_match` is the view generators read: no `CONFLICT`, no untrusted single source.
- **Finals in martj42** (no stage column): an edition's only match on its last day, and only when both teams won their previous match in that edition and the edition has no unscored rows. Otherwise no final is inferred (Arab Cup 2012 lacks its final, so its last-day third-place match is not taken for it). Two-legged finals keep their leg.
- **Competitions:** `data/config/competitions.toml` maps each source's ids to one Wikidata competition, with kind (`INTERNATIONAL` = national-team tournament, `LEAGUE`, `CUP`), names and edition naming; the tier always comes from `tiers.toml`. Coverage windows and the precedence table live in `sources.toml`.

| Measured on dev | Tier 1 | Tier 2 |
|---|---|---|
| Matches | 28,460 | 16,865 |
| `VERIFIED` / `SINGLE_SOURCE` / `CONFLICT` | 749 / 27,711 / 0 | 51 / 16,814 / 0 |
| Usable | 28,457 | 16,865 |

- Source pairs: Fjelstul × martj42 368 shared, 0 conflicts; Fjelstul × Transfermarkt 308, 0; martj42 × Transfermarkt 740, 0. The events check refused 157 Transfermarkt rows (124 disagreeing per club, 32 without goal events, 1 bad score), among them the AFCON 2026 Mali–Tunisia row that stored the shootout as the score, and the AFCON 2025 final, which looks awarded.
- Checked by hand: World Cup finals 2006, 2014, 2022 and Euro 2016, 2020 come out right and `VERIFIED`; AFCON 2017, Copa 2016 and UCL 2016 right but single-source. UCL 2005 is missing: no loaded source covers 2000–2011 club finals (the curated CSV).
- Skipped: 22 martj42 team names with no linked national team (168 rows, `.out/link-review-martj42.csv`, e.g. Guinea, Kuwait); Transfermarkt 2,559 rows with an unlinked team; 3 rows whose shootout kicks exceed the stored goals.
- **Open:** third-place matches and the UCL/EL knockout play-off round are kept (DEC-67's "play-offs" read as qualification and relegation play-offs, to be confirmed); the dated rule "Serbia before 2006-08 = Serbia and Montenegro" needs a review mark; competitions are not `core.entity` rows yet (the link step should add them).

**D.3d first goals slice (N2, 2026-11-19 design):** `core.goal` from Transfermarkt goal events only, for usable matches (`core.usable_match`): match, team, scorer, minute, penalty, own goal, assist provider. Own goals are kept and flagged. An assist counts only when the assist provider is in the scoring team's lineup for that match (the quality gate of D.3f, applied here first); dropped assists are counted and listed in `.out/review-assists.csv`. Fjelstul and martj42 goals come with a later slice. `kb bundle --auctions` builds the lists from `core.goal` (`08` §11.4).
- On a penalty, Transfermarkt's assist field names the fouled player ("Penalty: Fouled player"): never an assist.
- An assist with no lineup for its match cannot be checked and is dropped.
- **Measured on 2026-11-19 (dev):**
  - 125,057 goals (3,643 own goals, 10,595 penalties; 611 scorers not linked);
  - assists: 80,428 kept; dropped: 5,027 fouled players, 1,834 on own goals, 1,799 not in the lineup, 8,795 in matches with no lineup;
  - `kb ingest:matches` now takes about 19 s;
  - check by hand: Liverpool's 2018-19 Champions League scorers come out as the 9 real ones.

**N3 slice: lineups and vault facts (2026-11-19 design).** For `VAULT` (`08` §12.4):
- **`core.lineup_slot`** (D.3d) from Transfermarkt lineups of usable matches: match, team, player, starter, position, shirt number, captain. Players link through `core.entity_xref`; an unlinked player keeps its source id and is never used for a question. Fjelstul World Cup lineups come with N5 `LINEUP`.
- **D.3f gates on it, applied here first:** a team's lineup has 11 starters and at most one captain; a match that fails is listed in `.out/review-lineups.csv` and its lineup is not used.
- **Vault facts are read by `kb bundle --vaults`** straight from `core.match`, `core.goal` and `core.lineup_slot` (no `derived` view yet, as with N2). `TITLES_SINCE_2000` counts final winners (goals, then the shootout) only for competitions with a usable final for every edition since 2000.
- Every number is checked to be a non-negative integer before it is written (D.3f; `SHIRT_NUMBER` 1–99; updated 2026-11-25 from the original 0–9 cap).
- **Measured on 2026-11-20 (dev):** 40,187 matches with lineups, 1,595,649 slots (23,060 players not linked); the gates refused 81 matches (70 with two captains, 11 without 11 starters). `kb ingest:matches` now takes about 90 s. Check by hand: the 2019 Champions League final comes out with the right XIs, numbers and captains (Henderson, Lloris). The 2022 World Cup final has no Transfermarkt lineup; Fjelstul's lineups come with N5.

**N5 slice: World Cup lineups and famous matches (2026-11-19 design).** For `LINEUP` (`08` §14.4):
- **Fjelstul World Cup lineups into `core.lineup_slot`** (source `fjelstul`, from `player_appearances.csv`): starter, shirt number, coarse position (`GK`, `DF`, `MF`, `FW`). Fjelstul has no captain column. Players link through `kb link --source fjelstul` (the same D.3b step that links its teams).
- **One lineup per match and team:** when Transfermarkt and Fjelstul both have one, Transfermarkt's is used (captain, finer positions). The two must name the same 11 linked starters; a disagreement is listed in `.out/review-lineups.csv` and that lineup is not used (a D.3f gate, applied here first). A Fjelstul-only lineup is played without the armband.
- **Famous matches are read by `kb bundle --lineups`** straight from `core.match` and `core.lineup_slot`, as N2 and N3 do; D.3e's `famous_match` replaces the filter later. Default (DEC-80): tier-1 knockouts from the round of 16, tier-2 finals, and World Cup knockouts 2002–2022. `BIG_CLUBS` league matches wait for D.3e.
- **Not in N5:** the 2000–2011 Champions League finals (the curated CSV of D.3e) and Euro lineups (no source yet).
- **Measured on 2026-11-19 (dev, before the Fjelstul load):** 542 tier-1 knockout lineups and 228 tier-2 final lineups have all 11 starters in the catalog; Fjelstul has 220 World Cup knockout lineups 2002–2022 with 11 starters, to be counted again after linking.
- **Built 2026-11-20 (dev):** `kb ingest:matches` keeps 736 Fjelstul team lineups (World Cups 2002–2022, every stage) next to 80,374 Transfermarkt ones; the two sources share no World Cup lineup today (Transfermarkt's World Cup lineups are the 2026 group stage), so the disagreement gate found nothing yet. `kb bundle --lineups N` builds the rounds (08 §14.4).

**N8 slice: the link graph (2026-11-20 design).** For `ONE_TWO` (`08` §15.4):
- **`kb bundle --links`** reads `core.goal`, `core.lineup_slot` and `core.match` straight away, as N2, N3 and N5 do (no `derived` view yet), and writes `links.jsonl` and `link-matches.jsonl`. `--one-twos N` writes the seed rounds.
- **Gates:** both ends are catalog entities; tier-1 and tier-2 competitions only (DEC-67); knockout links only from the round of 16 on; starters only for the `FACED_*` types; own goals never count; assists only from the scoring team's lineup (already true in `core.goal`, D.3d).
- **Evidence:** one match per link, the most memorable: a final, then the latest knockout round, then the latest match. Its text is written by the pipeline in both languages (competition, season, stage, both teams, score), because national teams are not catalog entities.
- **Built 2026-11-20:** `kb bundle --one-twos N` writes the seeds and the graph; `--links` writes the graph alone; `--links-min-player-sitelinks` (development only) links only players at or above that many sitelinks, so a committed dev bundle stays small. The full graph is 281,231 links (40 MB `links.jsonl`, 8 MB `link-matches.jsonl`) and builds in about 17 s.
- **Size:** about 365,000 links on the dev knowledge base, with at most 45,322 evidence matches (every usable tier-1 and tier-2 match) (`08` §15.4). The committed dev bundle keeps only links between the entities its trimmed catalog keeps (`--catalog-min-player-sitelinks`), so it stays small.

**N6 slice: edition facts for TIME_MACHINE (2026-11-20 design; the first part of D.3e).** For `TIME_MACHINE` (`08` §21.4):
- **More goals into `core.goal`:** Fjelstul World Cup goals (player ids, linked through `core.entity_xref`, source `fjelstul`) and martj42 international goals (scorer names, linked by name among the players of that national team, ambiguous names left out and listed in `.out/review-goal-names.csv`). One goal list per match: Transfermarkt first, then Fjelstul, then martj42, the same rule as lineups (N5 slice); a disagreement on the scorers of a match is listed and that match's goals are not used.
- **National team → country:** each national team entity points at its country (Wikidata P17), so a winner is answered as a catalog `COUNTRY`.
- **`kb bundle --time-machines N`** reads `core.match` and `core.goal` straight away and builds the facts of `08` §21.4 per edition: winner and runner-up from the final (the shootout decides a draw), the final's scorers, the edition's top scorers (only when every match of the edition has goals that add up to its score), and the elimination of well-known teams in the knockouts. A fact is kept only when every accepted answer is a catalog entity.
- **Not in this slice:** the curated Champions League finals 2000–2012 (the rest of D.3e), venues and hosts (no source yet), Copa América (DEC-84).
**N9 slice: bridge boards (2026-11-20 design).** For `BRIDGE` (`08` §16.4):
- **No new data:** a board's answers are the scorers two clubs have in common in the `ONE_TWO` link graph (`SCORED_AGAINST` links, N8 slice).
- **`kb bundle --bridges N`** builds boards of `size × size` clubs (default 4) from the `--bridge-clubs` most popular catalog clubs (default 60): a seeded shuffle, then a repair search that swaps clubs until every neighbouring pair has `--bridge-min-answers` (default 3) common scorers; a board that cannot be repaired is dropped. Boards with the same clubs in the same places are written once. `--bridges` writes the link graph too, because the answers live there.
- **Measured on 2026-11-20 (dev):** 71% of random 4 × 4 boards from the top 60 clubs pass without repair; median 31 answers per line, 7 on the hardest.
- **Built 2026-11-21:** `kb/bridges.py`; flags `--bridges`, `--bridge-clubs`, `--bridge-size`, `--bridge-min-answers`. Board clubs are taken from the written catalog (with `--links-min-player-sitelinks`, the graph only links the kept players), so every board's answers are in the written graph. 200 boards from the full graph in 24 s.

**N7 slice: threads (2026-11-21 design).** For `THREAD` (`08` §17.4):
- **No new source for v1:** hops run on `core.match` (tier-1 and tier-2 finals and knockouts), `core.goal` (scorers by minute, assists), `core.lineup_slot` (captains) and `core.player_country` (one citizenship).
- **`kb bundle --threads N`** (`kb/threads.py`): walks from every final, hop by hop, and keeps a thread only when each room has exactly one answer given the room before it, the answers are all different and known (`--thread-min-player-sitelinks`, default 30), and no hop repeats in a row. Every hop names its match or stays in the current one, so nothing claims "ever" outside our data. Questions and jump questions are written from templates in both languages. Deterministic.
- **Measured 2026-11-21 (prototype on the dev knowledge base):** 7,740 threads from 193 finals at 30+ sitelinks; at most 3 per final (`--threads-per-final`) gives about 580.
- **Built 2026-11-21:** `kb/threads.py`; flags `--threads`, `--thread-min-player-sitelinks`, `--threads-per-final`. 313 threads from 154 finals on the full catalog (fewer than the prototype's 580: scorer hops are dropped in finals with an own goal, a missing minute or an unlinked scorer). Thread answers are added to a trimmed development catalog like any other answer.
- **Later slice (DEC-86):** coaches linked to Wikidata (Transfermarkt manager names, Fjelstul World Cup managers) and stadiums as a new catalog kind, each with their own hops.

**P8b slice: imposter secrets (2026-11-23).** For `IMPOSTER` (`08` §18.5):
- **No new source:** the secret is any catalog player above a sitelinks floor who has at least one club in the catalog (the clues are the players' own words).
- **`kb bundle --imposters N`** (`kb/imposters.py`; `--imposter-min-sitelinks`, default 60): lines `{ secret }` with slot 0 = the secret, spread over difficulties by sitelinks. Measured on the full catalog: 29 secrets at 100+, 418 at 60+, 2,102 at 40+.

**N10 slice: constraint cards and player facts (2026-11-25).** For `HIGH_PRESS` (`08` §20.5, ADR-0027):
- **No new source:** cards and facts come from careers, countries, birth years, lineups (positions) and finals with lineups (honours), read straight from `core`.
- **`kb bundle --press-rounds N`** (`kb/press.py`; `--press-min-player-sitelinks` 40, `--press-min-base-pool` 40, `--press-config config/press.toml`) writes the two files and `N` base-card rounds spread over difficulties, and prints the §20.5 measurement. The card rules (era windows, honours, club and country minimums, the stable-seasons rule) are `config/press.toml`, because they are open (DEC-89).
- **Facts have a time:** a league card needs a spell in a season the club played that league (league matches in `core.match`, 2012-13 on; before that only a club in the league at both ends of our data), never the club's league today (`core.club_league`); a club card needs a spell our league lineups do not contradict.
- **Measured on dev-0016 (2026-11-25):** 2,102 eligible players, 300 cards (`CLUB` 206, `ORIGIN` 71, `LEAGUE` 8, `HONOUR` 8, `POSITION` 4, `ERA` 3), 86 base cards with 40+ players; dealer rounds in 3-round battles with burned names reach depth 4 in 73%, depth 5 in 34%; a full hand at depth 4 in 42%. Euro and AFCON finals have no lineups yet, so they give no honour card.

**N12 / N13 slice: radar profiles, honours and exclusive lists (designed 2026-11-30).** For `RADAR` (`08` §22.4) and `EXCLUSIVE` (`08` §23.4), bundle `dev-0017`:
- **Honours:** Champions League titles from finals with lineups, World Cup status from the Fjelstul squads and appearances, and the Ballon d'Or from a hand-curated table (`data/kb_overrides/ballon_dor.csv`, reviewed by the product owner).
- **API-Football data is allowed again** (product owner, 2026-12-11; ADR-0034, DEC-109); until the first paid month is measured, Champions League titles come from finals with lineups and the curated winners table crossed with dated spells (`data/kb_overrides/ucl_winners.csv`), with a reviewed per-player override file for what stays uncertain.
- **`kb bundle --radar-min-pool 60 --exclusives N --exclusive-min-answers 8`** writes the profiles, the `RADAR` pool lines and the `EXCLUSIVE` lines, and prints the `08` §22.4 measurement. The `EXCLUSIVE` list kind `COMPETITION_COACHES` waits until coaches are in the knowledge base (§5.10 N7 note); the other kinds use our own sources.

**N15 slice: forged match cards (designed 2026-12-05).** For `FORGED` (`08` §26.6): `kb bundle --forged-cards N` (0 = every qualifying match) writes one line per pair of complete match cards (neighbours in difficulty, one card per player) from `core.match`, `core.goal` and `core.lineup_slot`, with the qualification checks and the competition list of `08` §26.6 (`--forged-competitions`, `--forged-min-famous-share`). `kb forged:measure` prints the qualifying matches per competition and stage, read-only. No new source and no KB schema change.
**N16 slice: club league goals from Wikidata (2026-12-05).** For `SIEGE` (`08` §25.4, §25.6), bundle `dev-0019`:
- **Qualifiers on `P54`:** `kb ingest` reads `pq:P1351` (goals scored) and `pq:P1350` (matches played) on each senior club spell statement (`core.career_spell.league_goals`, `league_apps`, nullable integers; `NULL` = unknown, never 0; non-numeric blank nodes stored as `NULL`). These are Wikidata's league totals (Wikipedia infobox numbers). Changing the SPARQL query invalidates the spell query cache once on the next `kb ingest`.
- **Quality filters** (applied when summing a player's league goals across all spells at one club): any spell carrying goals without apps makes the club total unknown; any spell with `league_goals > 1.5 × league_apps` makes it unknown; goalkeepers (`pos:GK`) never qualify for `LEAGUE_GOALS`; multiple spells at the same club add up (e.g. Cristiano Ronaldo at Manchester United: 84 + 19 = 103).
- **Overrides & review:** `data/kb_overrides/club_league_goals.csv` (`player_ref,club_ref,league_goals,league_apps,source,reviewed_by`) replaces the Wikidata sum for a pair when present. `kb bundle --sieges N` writes `.out/siege-league-goals-review.csv` listing every player-club pair at or above `--siege-goals-min` with raw spell counts for owner review.
- **Measurement:** `kb siege:measure` (read-only) prints, per qualifying club, how many eligible answers each of the four `SIEGE` kinds has and how many boards can be built.

**D.3d: typed match tables (resolved).**
- `core.competition` (ref, kind `LEAGUE` | `CUP` | `INTERNATIONAL`, tier, country) and `core.edition` (competition, season label, final year, winner, runner-up, host).
- `core.match`: edition, stage (`GROUP` … `FINAL`, `LEAGUE`), date, home and away team, goals, extra time, shootout score, venue.
- `core.goal` (scorer, team, minute, stoppage, penalty, own goal, assist), `core.lineup_slot` (team, player, starter, position, shirt number, captain), `core.card`, `core.shootout_kick` (team, player, order, scored), `core.match_coach` (team, coach), `core.transfer` (player, from, to, date, fee, loan).
- The DEC-67 filters run at load: date ≥ 2000-01-01, and source competition or round names on the excluded list (qualifiers, friendlies, play-offs) are dropped.

**D.3e: derived facts (schema `derived`, rebuilt from `core` on every run).**
- `honour` (team, competition, edition) and title counts; `edition_summary` (final score and scorers, top scorer, knockout path); `player_shirt` and `captaincy` deduped to distinct facts with from and to; `famous_match` (reason `FINAL` | `KNOCKOUT` | `BIG_CLUBS`, big-club list in config).
- The 2000–2011 club gap (Transfermarkt starts in 2012): the curated UCL finals CSV, plus xgabora for league scores.
- One view per game type for its generator (`game_mines_pool`, `game_auction_list`, …), written with each game's design.

**D.3f: quality gates (deterministic, fail the run).**
- A match's score equals its goals per team; a lineup has 11 starters and at most one captain per team.
- An assist comes from the scoring team's lineup (found on 2026-11-17: a Liverpool assist credited to a Leicester player).
- Numeric answers for `VAULT` are non-negative integers (`SHIRT_NUMBER` 1–99); every answer entity has an en and an ar name (§4.2).

**More lists for `AUCTION`, `HEX` and `EXCLUSIVE` (2026-12-01, `kb/lists_more.py`).** Beside a team's scorers and assisters of a season, the same three games now take the lists of `ExclusiveList` (squads, winning squads, Ballon d'Or windows) and three exact lists: `SCORERS_OVER` (players with N or more goals in a league season, N chosen so the list has 8-25 names), `FINAL_SCORERS` (players who scored in a final of a competition across the covered finals), `SHARED_CLUBS` (players who played for both of two clubs with 60+ sitelinks). A list is a round only when it is exact (no scorer unlinked, every finalist match complete) and every name is a catalog player.
- Every run prints facts per type per tier, link rate per source, and conflicts per source pair.

#### Measured so far (2026-11-17, downloaded files)

| Measure | Value |
|---|---|
| Transfermarkt: games / events / lineup rows / transfers | 88,959 / 1,274,470 / 3,179,017 / 175,166 |
| martj42: matches / goals / shootouts | 49,940 / 47,914 / 700 |
| Fjelstul: World Cup matches / with lineups | 964 / 764 |
| xgabora: club results 2000–2026 | 238,858 |
| Tier-1 and tier-2 knockout matches and finals in Transfermarkt | 555 / 1,508 |
| Template estimate, 2000 onward, before dedupe | ≈ 820k (tier 1 ≈ 372k) |

These are estimates before linking, resolution and dedupe; D.3 replaces them with measured counts.

**Commands:** `python -m kb sources:fetch [--source <id>] [--refresh]` (D.3a, done: 26 files, 4.9 M rows, about 24 s from local copies; `football_kb` grows to about 0.8 GB). Planned: `kb ingest:matches`, `kb links:review`, `kb report`. CLAUDE.md §6 gets them when they work.

### 5.11 Team logos (DEC-106, 2026-12-07)

The `LINEUP` screen shows both teams' crests (08 §14.4). They come from Wikidata and Wikimedia Commons, so they are free to show and need no paid source:

- **`core.team_logo`** (`kb_migrations/0012_team_logo.sql`): one row per team: the Commons file and where it came from, `P154` (the club's logo) or `FLAG` (a national team's country flag, `P41` of its `P1532`/`P17` country). Filled by `python -m kb logos:fetch`, for every team of `core.match`, through the SPARQL cache like every other query.
- **Override:** `kb_overrides/team_logos.csv` (`team_ref,logo_url,source`) fills or replaces a team's logo by hand, for a club Commons does not carry; each row names its source, so its licence can be checked. An override wins over Wikidata.
- **URL:** the bundle writes the Commons thumbnail URL (`upload.wikimedia.org/wikipedia/commons/thumb/…/250px-…png`), built from the file name, so the app loads a small PNG with no redirect. Commons serves only its standard thumbnail widths (120, 250, …): any other width is a 400.
- **Coverage measured 2026-12-07** on the 31 teams of the `dev-0020` LINEUP rounds: 18 have a logo: the 9 national teams (flags) and 9 of 22 clubs (Milan, Juventus, Bayern, Liverpool, Napoli, Roma, Dortmund, Schalke, Wolfsburg). Real Madrid, Barcelona, Atlético, Arsenal, Chelsea, both Manchester clubs, Tottenham, PSG, Monaco, Leverkusen, PSV and Sevilla have none on Commons (their logos are not under a free licence); the app shows their short code until an override is added.
- **Answer catalog (2026-12-11, games UX pass §4):** the same logos go to the catalog, so an answer that is a club shows its crest (البازر first). `kb logos:fetch` also covers every catalog `CLUB` (P154) and every catalog `COUNTRY` and `NATIONAL_TEAM` (the flag, P41), not only the teams of `core.match`, and reports how many of each got one; `catalog.jsonl` carries `logoUrl` (§5.4); the backend stores it on `answer_entities.logo_url` and adds it to `EntityRef` (`WEBSOCKET.md`). Bundle `dev-0026`. The catalog has no `NATIONAL_TEAM` lines today (`CATALOG_KINDS` is players, clubs and countries); the code handles them if they are added.
- **Measured 2026-12-11 (before the Wikipedia overrides):** 563 of 1,656 catalog clubs and 104 of 105 countries have a logo; 70 of the 106 clubs that are BUZZER answers. Clubs whose logo is not free (Al Ahly, Torino, Leicester, West Ham…) have no P154. **`kb logos:overrides --from-wikipedia --bundle <dir>`** (`kb/wikipedia_logos.py`) fills them: for every club without a logo that is an answer in the bundle or has popularity ≥ `--min-popularity` (60), it reads the logo file of the club's English Wikipedia article (the page image, else the infobox `image`/`logo` field), keeps it only when the file name says logo, crest, badge or emblem or carries the club's name and is no stadium, kit or map, and appends its 250 px thumbnail to `kb_overrides/team_logos.csv` with the file page as source (non-free logos, development only, DEC-66; to be cleared before release with DEC-110). After it, in `dev-0027` (the crests rebuilt on top of the H1 data fixes of `dev-0026`): 104 of 104 BUZZER club answers, every club answer of every enabled game, and 652 of 1,656 catalog clubs have a logo; only CAREER (switched off, DEC-88) still has 43 clubs without one.

### 5.8 D.2a: first generators (`CAREER`, `BUZZER`) and the `dev-0002` bundle

The first generated bundle. Its purpose: P6.1 needs published game content to play, and real data shows problems earlier than hand-written rounds. Grid and Who is the player? come in D.2b.

**Command** (from `data/`):

```
.venv/bin/python -m kb bundle --version dev-0002 --out bundles/dev-0002 --careers 60 --buzzers 60 --catalog-min-player-sitelinks 40
```

- **Input:** only `core.*`.
- **Output:** a bundle in the format of §5.4: `manifest.json`, `questions.jsonl`, `catalog.jsonl`.
- **Deterministic:** the same knowledge base and the same arguments give the same bytes, so the same checksum. Picks are sorted by popularity with fixed tie-breaks; there is no randomness.

**`CAREER` rounds:**
- **Eligible players:** both names; at least 3 senior spells; every spell has a start year; every club is in the catalog.
- **Content:** the spells in date order, loans kept and flagged.
- **Accepted answer:** the player.

**Fame floor (product owner, 2026-12-01).** A question is only about people everyone knows: "Marlon King of West Ham" is not a question, Frank Lampard is. `config/fame.toml` sets the floor by Wikipedia article count (`core.entity.sitelinks`): **60** for a player a question is about or answers (about 450 players), **40** for a player who is only context (the assist giver), **40** for every club named. Wikipedia undercounts Egyptian and Arab stars, so `kb_overrides/famous_players.csv` lists the ones the floor would wrongly drop (Mido, Aboutrika, Hossam Hassan, El-Hadary...). It applies to every generator that goes through `QuestionContext` (`kb/question_context.py`): `BUZZER`, `WHO_IS_PLAYER`, `CAREER`, the numbers of `VAULT`. `--fame <file>` points a bundle at another floor.

**`BUZZER` templates (`kb/buzzer*.py`, 40 of them).** Each template's text is written once by a person in EN and AR, with the same number of steps in both, and the facts go from vague to specific. `--buzzers N` is **per template**, and a bundle picks at most `N` of each, spread over difficulties, one per subject, and no player in more than 6 or match in more than 5 questions. The answer is an entity (`CLUB`, `COUNTRY`, `PLAYER`) or a `NUMBER` (`answerNumber`).

| Group | Templates (`name`) | Answer |
|---|---|---|
| Career (`kb/buzzer_career.py`) | `first-club`, `joined-in-year`, `previous-club`, `loan-club`, `between-clubs`, `longest-spell-club`, `career-ended-at`, `nationality` | club or country |
| Career numbers | `joined-club-year` | `NUMBER` |
| Finals (`kb/buzzer_finals.py`) | `final-winner`, `final-loser`, `final-on-penalties`, `knocked-out` (single-leg knockouts of tournaments), `final-first-scorer`, `final-winning-goal`, `final-last-goal`, `final-assist`, `final-captain`, `final-brace`, `final-hat-trick`, `final-penalty-scorer` | team (a national team is answered with its country) or player |
| Finals numbers | `final-shirt-number`, `final-goals-scored` | `NUMBER` |
| Seasons (`kb/buzzer_seasons.py`) | `league-champion`, `league-runner-up`, `top-scorer`, `top-scorer-club` | club or player |
| Seasons numbers | `top-scorer-goals` | `NUMBER` |
| Honours (`kb/buzzer_honours.py`) | `ballon-dor-winner`, `european-cup-winner`, `world-cup-golden-ball`, `world-cup-golden-boot`, `world-cup-golden-glove`, `world-cup-best-young-player`, `transfer-buyer`, `transfer-seller` | player or club |
| Honours numbers | `ballon-dor-count`, `european-cup-titles`, `transfer-fee` (million euros) | `NUMBER` |

Rules that make a template make sense: a **final** question needs both teams famous and, for "who scored", goal rows that add up to the score with every scorer linked, no own goal and no two goals in the same minute; a **league table** needs every pair of clubs to have played, and a champion or runner-up leads the next club by 4 points (a deduction we do not know of cannot flip it); a **top scorer** needs complete goal rows and a lead bigger than the goals whose scorer is not linked; a **career is over** (`career-ended-at`, `longest-spell-club`) only when its last spell closed 3 years before the knowledge base, and the longest spell leads by 2 years; a **transfer fee** is a whole number of at least 20 million euros. A national team has no catalog entity, so it is answered with its country, matched by the English label without "national football team".

The giveaway check of §5.5 runs here too: a round whose steps contain the answer's name is dropped.

**`WHO_IS_PLAYER` rounds (P6.2):** built only from facts the knowledge base has, for famous players. The clues go from hardest to easiest; a player needs at least 4 of the career clues below, and gets up to 3 more from the table after it (`kb/who_clues.py`, a fixed pseudo-random pick per player so the bundle shows many kinds):

| Clue `kind` | EN | AR | Skipped when |
|---|---|---|---|
| `BIRTH_YEAR` | Born in 1985 | من مواليد 1985 | Unknown birth year |
| `CLUB_COUNT` | Senior clubs: 6 | عدد أنديته: 6 | — |
| `FIRST_CLUB` | Started his senior career at Sporting CP | بدأ مسيرته مع سبورتينغ لشبونة | Two spells start the same first year |
| `LOAN` | Was loaned to Preston North End in 1994 | انتقل معارًا إلى بريستون نورث إيند عام 1994 | No loan |
| `NATIONALITY` | Nationality: Portugal | الجنسية: البرتغال | No citizenship in the catalog |
| `LONGEST_SPELL` | At Real Madrid from 2009 to 2018 | في ريال مدريد من 2009 إلى 2018 | — |
| `LAST_CLUB` | Current club: Al-Nassr / Last club: … | ناديه الحالي: النصر / آخر أنديته: … | — |

Extra clues (`kb/who_clues.py`; rank order between and after the career clues; a clue is skipped when its fact is unknown):

| Clue `kind` | EN | AR |
|---|---|---|
| `HEIGHT` | Height: 185 cm | الطول: 185 سم |
| `FOOT` | Left-footed | يلعب بالقدم اليسرى |
| `POSITION` | Plays as a defender | يلعب في مركز دفاع |
| `TRANSFER_FEE` | Joined Man United for a reported €105 million in 2016 | انضم إلى مانشستر يونايتد مقابل 105 مليون يورو حسب التقارير عام 2016 |
| `TOP_SCORER` | Top scorer of the Premier League in 2018-19 | هدّاف الدوري الإنجليزي الممتاز موسم 2018-19 |
| `SCORED_IN_FINAL` / `CAPTAIN_IN_FINAL` | Scored in / Captained his team in the 2013-14 Champions League final | سجّل في / قاد فريقه كقائد في نهائي … |
| `WON_EURO` / `WON_CHAMPIONS_LEAGUE` / `WON_WORLD_CUP` | European champion in 2016 / Won the Champions League 2 times, last in 2015-16 / World Cup winner in 2014 | بطل أمم أوروبا / فاز بدوري أبطال أوروبا / بطل كأس العالم |
| `BALLON_DOR` | Won the Ballon d'Or in 2008 / 3 times | فاز بالكرة الذهبية عام 2008 / 3 مرات |

The same career rules as `CAREER` apply (dated spells, at most one open spell). Clue counts per round are content; how many a game reveals is the round itself. The giveaway check drops a round whose clues contain the player's name.

**`GRID` rounds (P6.4, mixed columns since `dev-0028`, games UX pass §11.2):** rows are 3 clubs. Columns are 3 nationalities on a classic board; a share of boards (`--grid-mixed-share`, default 0.6) swaps one of them for another club or for an honour won (`COMPETITION_WON`: the World Cup or the Ballon d'Or). A board has at most one column that is not a nationality, and a row club is never a column.
- **Valid players of a cell:** every catalog player with any spell at the row club (dated or not) who also has the column's citizenship, a spell at the column club, or the honour. World Cup winners come from the Fjelstul squads and the winning sides of finals with lineups; Ballon d'Or winners from `kb_overrides/ballon_dor.csv`. Answers list them most popular first, so a bot's "correct" pick is the famous one.
- **Honours in the catalog:** the catalog has no competitions from Wikidata, so `kb/grid_honours.py` writes the two lines (kind `COMPETITION`, names and aliases in both languages).
- **Candidates:** the 30 most famous clubs and 12 most famous countries, fame being the summed popularity of their players (until `dev-0027`: the longest player lists, which brought Genoa and Espanyol before Chelsea and Bayern). Every combination is tried, and a board is kept only if each cell has at least `--grid-min-answers` players (default 3).
- **Variety:** a club or a country appears in at most a few boards of one bundle. Each honour gets its own share of the mixed boards, so the World Cup's many winners never crowd out the Ballon d'Or; a kind that comes up short leaves its place to any other.
- **Difficulty:** from the emptiest cell: many answers is easy, few is hard.
- **Key:** `grid:<row qids>:<column qids>` in board order.

**`AUCTION` lots (N2):** 3 lists per round (a club's scorers or assist providers in one competition season, 6 to 30 names, every name in the catalog); `--auctions N`, rules in `08` §11.4.

**`MINES` categories (N1):** a club plus a citizenship or a decade, with 20 to 40 players, from the 100 most popular clubs (`--mines N`, `--mines-min-answers`, `--mines-max-answers`, `--mines-clubs`); rules, keys and difficulty in `08` §10.4.

**`SIEGE` boards (N16, `kb/sieges.py`):** 5×5 boards of clubs, each cell assigned one of `UCL_WINNER`, `BALLON_DOR`, `WORLD_CUP_WINNER`, or `LEAGUE_GOALS` (`--sieges N`, `--siege-goals-min` 100, `--siege-min-answers` 3, `--siege-min-club-players` 150, `--siege-max-club-repeats` 3, `--siege-max-kind-share` 0.4). Slot `row × size + col` lists every eligible pool player matching the cell's rule (press cards `club:<qid>` + radar profiles + Wikidata club league goals). Writes `.out/siege-league-goals-review.csv`; rules, keys, topics and difficulty in `08` §25.6.

**Difficulty:** a first guess from popularity (Wikipedia sitelinks). Answer statistics recalibrate it later (`calibrated_difficulty`).

| Sitelinks | ≥ 100 | 60-99 | 40-59 | 20-39 | < 20 |
|---|---|---|---|---|---|
| Difficulty | 1 | 2 | 3 | 4 | 5 |

Picks are spread over the difficulties, so a short bundle is not all difficulty 5.

**Keys and provenance:**
- **External keys** stay the same across regenerations, so a regenerated bundle updates or versions a round instead of duplicating it (§5.5): `career:<qid>`, `buzzer:first-club:<qid>`, `buzzer:joined-in-year:<qid>:<year>`, `buzzer:nationality:<qid>`.
- **Provenance:**
  - `facts`: the Wikidata statement ids that were used.
  - `sources`: `wikidata`.
  - `licenses`: `CC0-1.0`.
  - `kbVersion`: `wikidata-<date of the last ingest>`.

**Catalog in a dev bundle:** the full catalog is about 6 MB, too big to commit. `--catalog-min-player-sitelinks` keeps players at or above the bar, and adds every club and country a kept player's career or citizenship points at, plus everything the content references. Production bundles leave the flag out and carry the whole catalog.

**Review and publishing:** generated rounds are `DRAFT` until a person reviews them (§5.3).
- **Development:** to play a dev bundle anyway, `questions:publish <version> --include-drafts`. The command refuses this flag in production (`NODE_ENV=production`, the same switch that turns off the dev tools).
- **Production:** publishes only reviewed content.

**Freshness (DEC-62, Pending):** the career of an active player (open last spell) is wrong after his next transfer. D.2a sets `validUntil = null`, and every new bundle regenerates careers. Whether active careers should also expire on their own is DEC-62.
