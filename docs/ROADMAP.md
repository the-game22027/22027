# Implementation Roadmap

Ordered by dependencies, not by the feature list. Each phase ends with a demoable result and explicit exit criteria. Durations are not estimated here on purpose; track them as you go.

## Dependency view

```mermaid
flowchart LR
  P0[P0 Foundation] --> P1[P1 Auth + Users]
  P0 --> P2[P2 Football mock data + simulator]
  P1 --> P3[P3 Predictions + rule sets + points ledger]
  P2 --> P3
  P3 --> P4[P4 Leaderboards]
  P0 --> P5[P5 Question bank + import]
  D[Track D: Python KB + templates] --> P5
  P5 --> P6[P6 Quiz battles: engine + matchmaking + bots - CORE]
  P1 --> P7[P7 Friends + blocks + prediction visibility]
  P3 --> P7
  P6 --> P8[P8 Private battle rooms]
  P7 --> P8
  P2 --> P9[P9 MOTM prediction - see D.4]
  P4 --> P10[P10 Private leagues]
  P7 --> P10
  P1 --> P11[P11 Facebook + X adapters]
  P8 --> P12[P12 Production hardening]
  P10 --> P12
  P11 --> P12
  P9 --> P12
  P4 --> P13[P13 Sponsored monthly cup - after launch]
  P6 --> P13
  P12 --> P13
```

Changes vs the original proposed order, and why:

- **Points ledger moves into P3** with predictions: scoring needs somewhere to write, and the ledger is what makes recalculation possible from day one.
- **Leaderboards move up to P4:** predict → points → rank is the core loop; everything after it plugs into the same ledger.
- **Quiz battles are core and come right after the points loop (P5-P6, ADR-0010).** The Daily Quiz phase is gone; the battle engine, matchmaking and bot fallback come first because they make the feature playable even with very few users.
- **Order change (2026-11-10, product owner): question bank and battles (P5-P6) come before prediction scoring (P3.2-P3.3) and leaderboards (P4).** Prediction rules are not settled yet. The predictions and battles boards are separate (DEC-18), so battles do not wait for prediction scoring. They share only the generic plumbing (the `point_entries` ledger and the leaderboard projection), which is built at the end of P6 for the `BATTLES` category first; prediction scoring writes into the same ledger when it is picked up again.
- **Scope change (2026-11-10, product owner; ADR-0015, ADR-0016): battles are several game types with typed answers, not multiple choice.** v1.0 games: Buzzer, Career, Who is the player?, Tiki Taka Toe (if the data supports it), and Imposter in private rooms (P8). Consequences: the P5.2 and P6 designs are rewritten before any code (step "G0" below); Track D becomes the critical path, because Career and Tiki Taka Toe need player career data and Arabic names that our local data does not have; no monetization at launch. The effort table below predates this change and is re-estimated when G0 is done.
- **Friends before private rooms:** room joins need block checks (`social`), and friends are who you invite.
- **MOTM moves later (P9):** it is independent and can slot anywhere after P2.
- **Track D (Python knowledge base) runs in parallel** from P2 because it has no dependency on the NestJS code, only on the bundle contract. Battles can be played without limit, so the bank must be large before launch (risk K-09). P5-P6 can start with a small hand-written dev bundle.
- **Facebook and X adapters go late (P11):** the identity model is built in P1, so adding providers later changes no schema (DEC-26).

## Phases

### P0 — Foundation
- Monorepo layout from `CLAUDE.md` §4; Docker Compose (Postgres with `app` + `football_kb` DBs, Redis with `noeviction`); `.env.example`.
- NestJS app with `main.api.ts` and `main.worker.ts`; config schema validation; `nestjs-pino`; request id via `nestjs-cls`; problem+json filter; `ValidationPipe`; URI versioning; Swagger at `/docs`; health checks.
- Shared kernel: `Clock`, UUID v7 ids, `DomainError`.
- Prisma setup (multi-file schema), `@nestjs-cls/transactional`; `outbox_events` + publisher loop + BullMQ wiring + Bull Board.
- Testing harness: Jest unit, Testcontainers integration, Supertest e2e; dependency-cruiser boundary rules; CI pipeline.
- **Exit:** `docker compose up` + API/worker start; `/health/ready` green; one sample event goes from outbox to a BullMQ handler in an integration test; boundary lint fails on a deliberate violation.

### P1 — Auth + Users
- `users` (profile, privacy settings), `auth` (identities, sessions, JWT, refresh rotation with reuse detection), Google adapter, a dev/test fake sign-in, session list/revoke, `GET/PATCH /me`, account deletion request (fan-out handlers stubbed per module as modules arrive).
- **Exit:** e2e: sign in with a test-signed Google token → `/me` → refresh → reuse old refresh → family revoked; WS handshake guard tested with a dummy gateway.
- **Delivered in 4 PRs** (each reviewed and merged before the next):

| PR | Scope | Learning cards |
|---|---|---|
| P1.1 Design | Phone sign-in removed (ADR-0012); this plan; P1 notes in `04-auth.md` §11 | none (docs only) |
| P1.2 Schema + tokens | `users`, `user_profiles`, `user_privacy_settings`, `auth_identities`, `sessions` + migration; JWT key config + `keys:generate`; token service (sign/verify access JWT, generate/hash refresh tokens) | JWT, hashing tokens at rest |
| P1.3 Sign-in + refresh | Google ID token verifier, dev/test fake sign-in, `SignInWithVerifiedIdentity`, `POST /v1/auth/google`, `POST /v1/auth/refresh` with rotation and reuse detection | OpenID Connect token verification, refresh rotation, row locking |
| P1.4 Guards + me | Global `JwtAuthGuard` + `@Public()`, `POST /v1/auth/logout`, sessions list/revoke, `GET/PATCH /v1/me`, `DELETE /v1/me` (request only), WS handshake guard, rate limits on `/v1/auth/*`, exit e2e | Authentication vs authorization, rate limiting, soft delete |

- **Not in P1:** Facebook and X (P11), identity linking/unlinking (needs a second provider, P11), `favouriteTeamId` (needs `teams`, added in P2), deletion finalization after the grace period (P12).

### P2 — Football mock data + simulator
- Competitions/seasons/teams/players/matches/squads with AR/EN names; `FootballDataProvider` + `MockFootballProvider`; `ApplyProviderMatchUpdate` with versioning; lifecycle events via outbox; simulator CLI commands and scenarios.
- **Exit:** `mock:run-day` plays a matchday producing `MatchStarted/Finished` events; `GET /v1/matches` lists fixtures with `predictable` computed server-side.
- **Delivered in 3 PRs:**

| PR | Scope | Learning cards |
|---|---|---|
| P2.1 Schema + read API | Football tables, `FootballQuery`, `GET /v1/competitions`, `/v1/matches`, `/v1/matches/{id}`, `/squads`, request locale, `favouriteTeamId` | Keyset pagination, composite indexes, translated names, request pipeline |
| P2.2 Provider + lifecycle | `FootballDataProvider`, `MockFootballProvider` + seed, `ApplyProviderMatchUpdate` (idempotent, out-of-order, `version`), match state machine, outbox events, sync job | State machines, out-of-order updates, optimistic vs pessimistic locking, scheduled jobs |
| P2.3 Simulator | `nest-commander` CLI, `mock:*` commands, scenarios, `mock:run-day`, exit e2e | CLI entry points, simulating time |


### P3 — Predictions + rule sets + points ledger
- `prediction_picks` model, submit/edit with DB-clock lock, revisions, `PredictionScorer` driven by `scoring_rule_sets`, scoring job, void/carry-over policies behind config, `points` module recording/superseding.
- **Exit:** concurrency test around kickoff passes; result correction rescoring supersedes ledger entries; two different rule-set configs produce different points (proves nothing is hard-coded).
- **Delivered in 3 PRs:**

| PR | Scope | Learning cards |
|---|---|---|
| P3.1 Submit | `predictions`, `prediction_picks`, `prediction_revisions`; `PUT` and `GET /v1/matches/{id}/prediction`; database-clock lock; kickoff concurrency tests | Database clock for deadlines, shared vs exclusive locks |
| P3.1b Prediction week | Offered matches by config rules (`prediction_offered_matches`), the week window (Saturday, Cairo; up to tomorrow), `GET /v1/prediction-week`, `MATCH_NOT_OFFERED`, the weekly double (`prediction_doubles`, `isDouble`); 03 §1.6, ADR-0039 | Lazy offering, one slot under a lock (**Done 2026-12-06**) |
| P3.2 Scoring | 03 §1.7: the `PREDICTION` rule set, the pure scorer (score tiers, weekly double, MOTM +5), one scoring job per match on `MatchFinished`, `MatchResultCorrected` and `MatchFinalFactsStored`, `prediction_scores`, ledger entries with supersession, PREDICTIONS tie-breakers (DEC-23), `score` on the prediction | Score the current state keyed by version, stale-run guard (**Done 2026-12-11**) |
| P3.3 Voiding + history | Void and carry-over policies (DEC-24, 7 days), `GET /v1/me/predictions`, P3 exit e2e | To be named with the PR |

### P4 — Leaderboards
- Period calculator (timezone + season calendar config), periods lifecycle job, incremental recompute per (period, user), rebuild command, keyset pagination, my-rank endpoint, snapshots at finalization.
- **Exit:** rebuild equals incremental result on a seeded dataset; DST/new-year period tests; leaderboard page query uses the index (EXPLAIN check).

### Track D (parallel, Python) — Knowledge base + templates
- **Added by ADR-0015, now first in line:** the answer catalog (players, clubs, national teams, competitions with Arabic and English names and alternative names) and player careers, from Wikidata (CC0). Our local openfootball copy has about 32,000 players but no career history.
- `football_kb` raw/staging/core for a first small slice: martj42 international results + openfootball top-5 + World Cup; entity crosswalk; facts with provenance; 10-20 bilingual templates; deterministic validation; bundle writer. Ollama phrasing optional and off by default.
- **Exit:** a bundle of ≥ 1,000 validated questions with a 200-question human review sample ≥ 98% correct (Arabic reviewed by a native speaker). **Before public launch:** several thousand questions, sized from expected battles per active user per week × `roundCount`, since a player never sees a question twice while unseen ones remain (DEC-44, risk K-09).

### G0 — Game types design (docs only, before P5.2 and P6)
- Rewrite for ADR-0015: `WEBSOCKET.md` (reveal, buzz, typed answer, turns), `03-workflows.md` §4 (shared engine + game rules), `02-database.md` (rounds, buzzes, answers, answer catalog), `07` (catalog and content shapes in the bundle, Wikidata as the career source), `01-modules.md`. Data check for Tiki Taka Toe: enough players per club and country pair.
- **Exit:** the four launch games can be walked through message by message from the docs; every number is named as configuration; the Tiki Taka Toe data check has a yes or no.
- **Done (2026-11-10):** `architecture/08-battle-games.md` (engine + game rules + catalog); `WEBSOCKET.md`, `API.md`, `01`, `02`, `03`, `07` updated; data check passed for `GRID` and `CAREER` (`07` §4.1); Arabic names are the data gap.
- **Order after G0:** D.1 (Wikidata → `football_kb`: players, clubs, careers, Arabic names; catalog export) → P5.2 (catalog + game content import, selection, answer checking; dev bundle rewritten as `BUZZER` + a few `CAREER` items) → P6.1 (engine + `BUZZER`, bot) → P6.2 (`CAREER`, `WHO_IS_PLAYER`) → P6.3 (matchmaking per game type, reconnect, forfeit, sweeper) → P6.4 (`GRID`). D.2 (generators for every game type) runs alongside P6: D.2a (`CAREER` and `BUZZER` generators, the `dev-0002` bundle, 07 §5.8) comes before P6.1; D.2b (`GRID`, `WHO_IS_PLAYER`) before P6.2 and P6.4. **D.3** (owner, 2026-11-11; widened 2026-11-18 by ADR-0022 and 07 §5.10): match data from several sources (Transfermarkt datasets, Fjelstul World Cup DB, martj42, openfootball, xgabora, hand-curated finals) in six steps: D.3a raw landing (**done 2026-11-18**: `sources:fetch`), D.3b linking (`core.entity_xref`), D.3c claims and conflict resolution, D.3d typed match tables, D.3e derived facts, D.3f quality gates. Scope and tiers in DEC-67, licences pending in DEC-66. Topic tags on every round (ADR-0020); its app side (`questions.topics`, the `topics` selection filter, `GET /v1/battle-topics`) ships with it, and the room filters with P8.

### P5 — Question bank + import
- Tables, `questions:import` / `publish` / `disable` CLI, selection queries (locale intersection, difficulty/category balance, exclusion list), answer key, playable payload mapper, question reports endpoint, `BattleCompleted` stats handler (can be wired in P6).
- **Exit:** importing the same bundle twice is a no-op; a changed served question is versioned, not overwritten; payload mappers never expose correctness (test).
- **Delivered in 2 PRs:**

| PR | Scope | Learning cards |
|---|---|---|
| P5.1 Import | Question tables (stats tables come with their `BattleCompleted` handler in P6), bundle validation, `questions:import`, a hand-written dev bundle of about 50 EN/AR questions | Content hash, immutable served content, partial unique index, advisory locks |
| P5.2 Catalog + game content | Answer catalog tables and import (`catalog.jsonl`), `GET /v1/answer-catalog` with `ETag`; `game_type` / `answer_kind` / `content` columns and `question_answers`; import checks per game type (`07` §5.5); `ContentSelector`, `RoundContentQuery`, `AnswerChecker`; `questions:publish` / `questions:disable` (question reports move to P6: they need `battle_rounds`). Delivered as P5.2a (import) and P5.2b (serving, `08` §5.4-5.6) | Bulk upsert with `unnest`, discriminated unions, HTTP caching with `ETag`, random sampling in SQL |

### P6 — Quiz battles: engine + matchmaking + bot fallback (CORE)
- **Rescoped by ADR-0015 (details in G0):** the engine is shared and each game type adds its rules. Build order: engine + the buzz mechanic with `BUZZER`, then `CAREER` and `WHO_IS_PLAYER` (same mechanic, new content), then `GRID`. The text below still describes the shared parts; "answers" now means buzzes and typed answers.
- `/battles` gateway per `WEBSOCKET.md`; battle engine for 2..N participants; question selection with recent-exposure exclusion (DEC-44); question reports endpoint; readiness, rounds, answers, scoring and placements from the BATTLE rule set with per-mode points (DEC-33/41); persistence of every transition; reconnection/resync; forfeit; Redis matchmaking queue + matcher loop; bot fallback with `BotPlayer` profiles (DEC-39/43); activity guard; `GET /v1/me/play-state`; completion → outbox → ledger → leaderboards (the generic `points` ledger and the leaderboard projection are built here for the `BATTLES` category, see the order change above); stale battle sweeper.
- **Exit:** WebSocket test suite for happy path, duplicate/late/out-of-order messages, disconnect/reconnect, forfeit, ready timeout; bot fallback fires after the configured wait and the bot battle replays identically with a fixed seed; two rule-set configs give different per-mode points (proves DEC-41 is config); a 3-participant battle runs in tests even though matchmaking only makes 1v1.
- **Delivered in slices** (each one playable end to end):

| PR | Scope | Not yet |
|---|---|---|
| P6.1 Engine + `BUZZER` + bot | Tables `battles`, `battle_participants`, `battle_rounds`, `battle_round_actions` (`rule_set_id` nullable until P6.5); battle config file (ADR-0018); `/battles` gateway with `time:sync`, `matchmaking:join` / `leave`, `battle:ready`, `round:buzz`, `round:answer`; **every join becomes a bot battle after `botFallbackAfterMs`** (no human pairing yet); the engine (one command queue per battle, timers, `seq`, persistence, ready timeout, completion); `RevealAndBuzzRules` for `BUZZER`; bot strategy with seeded profiles; in-game score and placements; activity guard in Redis; on boot, unfinished battles become `ABANDONED` | Human pairing, reconnect and resync, forfeit, ledger points |
| P6.2 `CAREER`, `WHO_IS_PLAYER` | Content kinds for the same rules: steps rendered per locale from spells (club names from the catalog, `showYears`) and clues; both game types in the battle config; the `WHO_IS_PLAYER` generator (the D.2b part that P6.2 needs) and the `dev-0003` bundle | `GRID` generator (with P6.4) |
| P6.3 Matchmaking and resilience | Redis queue per game type and matcher loop (human vs human, content in both players' locales), bot fallback from the queue, ghost tickets; `battle:resync` and snapshots (the resyncing socket becomes active); disconnect grace, forfeit (`battle:forfeit` and grace expiry), `ABANDONED` when no human is left; `GET /v1/me/play-state`, REST join and leave | Stale battle sweeper (needs several API instances, 05 §1); blocked pairs (P7) |
| P6.4 `GRID` | `GridRules` (turns, claims, line, draw, skips, timeouts), the grid bot, round runners per mechanic (08 §2.4), `grid:claim` / `grid:skip`, the `GRID` generator (clubs × nationalities, 07 §5.8) and the `dev-0004` bundle | Club × club boards, `COMPETITION_WON` |
| P6.5 Points | Three PRs. **P6.5a ledger:** `scoring_rule_sets` + `point_entries`, the `BATTLE` rule set (`08` §6.1) and `battles:activate-rule-set`, ledger points at battle completion, the `BattleCompleted` → `point_entries` handler (the first outbox subscriber). **P6.5b leaderboards:** periods in `Africa/Cairo` (DEC-15/16) from a calendar config, the `PointsRecorded` projection, the three `GET /v1/leaderboards` endpoints (03 §5.6; closing jobs wait for the prize work). **P6.5c questions:** the `BattleCompleted` → `question_stats` handler, `POST /v1/questions/{id}/reports`. P6.5a **Done (2026-11-12)**, PR #46; P6.5b **Done (2026-11-12)**, PR #47; P6.5c **Done (2026-11-12)** | `PREDICTIONS` board entries (need P3.2 scoring), snapshots and prizes (DEC-28/47), friends board (P7), automatic disabling by report count (a product rule), difficulty calibration from the stats |
| P6.6 Typed text answers | ADR-0021: `{ text }` answers, `AnswerChecker.judgeTypedText` (normalizer in TypeScript with the `07` §5.7 vectors, edit distance, distinctive words, exact-match guard), `answers.*` config, `name_words` + GIN index, `answer_text` / `answer_match` on actions, pipeline `nameWords`; remove `GET /v1/answer-catalog`. Before M3, so the app is built against text answers. **Done (2026-11-12)**, with the `dev-0005` bundle | Tuning the tolerance numbers from logged `answer_match` values (playtesting) |

### P7 — Friends + blocks + prediction visibility
- Friend requests, friendships, blocks, user search; `PredictionVisibilityPolicy`; friends' predictions endpoints; blocked pairs skipped by the matchmaker. Two PRs: **P7a** friends, blocks, search and per-user rate limits (#52); **P7b** prediction visibility and the matcher (03 §7.1). **Done (2026-11-13).**
- **Exit:** visibility matrix tests (owner, friend before/after kickoff, non-friend, blocked) for every read path.

### Track N — New game types (DEC-68; before P8)
- **Order change (2026-11-18, product owner):** D.3 and track N come before P8 private rooms. The new 1v1 games are the product's edge, and P8 waits for DEC-58 (Imposter rules) anyway.
- **Order change (2026-11-20, product owner):** N8 `ONE_TWO` is built right after N5 and before N6 and N7. **Then N9 `BRIDGE` (2026-11-20, product owner: "i loved الكوبري"):** it runs on the same link graph, so it comes next; N6 `TIME_MACHINE` is parked (design PR #90 not merged). Its data is already in the knowledge base, while N6 waits for D.3e `edition_summary`.
- **Every N phase starts with its design section in `08`** (rules, messages, config, open rules as DECs), then the generator, the engine rules, the bot and tests, and a dev bundle. About 3-5 focused days each.

| Phase | Game type | Data it needs | Starts after |
|---|---|---|---|
| N0 Shared engine pieces (**design done 2026-11-18**: 08 §9, ADR-0023; **first-mover phase built 2026-11-19**; helpers come with N1) | all | none: rock-paper-scissors to pick who starts, simultaneous vs turn-based rounds, rounds with several accepted answers, lockout after a wrong answer (`08`) | D.3a (docs in parallel) |
| N1 `MINES` (لغم) (**design done 2026-11-19**: 08 §10, DEC-72..75; **backend + generator built 2026-11-19**) | club + nationality and club + decade pools | careers and nationalities we already have, plus the cities-as-clubs fix (D.3b) | N0 |
| N2 `AUCTION` (المزاد) (**design done 2026-11-19**: 08 §11, DEC-76, DEC-77; **goals, generator and backend built 2026-11-19**) | lists of 6-30 answers (scorers, assisters per club and competition season) | D.3d goals and assists | D.3d |
| N3 `VAULT` (الخزنة) (**design done 2026-11-19**: 08 §12, 07 §5.10 N3 slice, DEC-78; **lineups, generator and backend built 2026-11-20**; **multi-digit answers opened 2026-11-25**) | facts with numeric answers (scores, goals, shootouts, shirt numbers 1–99, national titles since 2000) | D.3d matches, goals and lineups (`core.lineup_slot`) | N2 |
| N4 `HEX` (الهجمة) (**design done 2026-11-20**: 08 §13, DEC-79; **generator and backend built 2026-11-20**) | name answers filtered by first letter | the N2 lists and other name templates; Arabic names linked | N2 |
| N5 `LINEUP` (التشكيلة) (**design done 2026-11-19**: 08 §14, 07 §5.10 N5 slice, DEC-80; **World Cup lineups, generator and backend built 2026-11-20**) | starting XIs of famous matches, captains, a bench player as the fake | D.3d lineups (N3) plus Fjelstul World Cup lineups (N5 slice); D.3e `famous_match` and the curated 2000–2011 finals come later | N3 |
| N6 `TIME_MACHINE` (آلة الزمن) (**design done 2026-11-20**: 08 §21, 07 §5.10 N6 slice, DEC-84) | one tournament edition per year (finals, scorers, top scorers, knockout paths) | the N6 slice of D.3e: Fjelstul and martj42 goals into `core.goal`, national team → country, edition facts; the curated 2000–2012 finals later | N8 |
| N7 `THREAD` (الخيط) (**built 2026-11-21**: 08 §17, 07 §5.10 N7 slice, DEC-86 Pending) | 5-room chains where every room has exactly one answer | v1: matches, goals, assists, captains, nationalities (all in the knowledge base); coaches and stadiums in a later slice | none for v1 (N6 parked) |
| N8 `ONE_TWO` (وان تو) (**design done 2026-11-20**: 08 §15, 07 §5.10 N8 slice, DEC-81; **link graph, generator, backend and mobile data layer built 2026-11-20**, before N6) | a rally on a link graph between catalog entities: faced in a final or a knockout, scored in the same match, assists, scored against a club | D.3d goals and lineups (built); no new source | N5 |
| N9 `BRIDGE` (الكوبري) (**built 2026-11-21**: 08 §16, 07 §5.10 N9 slice, DEC-85 Pending) | dots and boxes on a board of clubs: a line needs a player who scored against both | the N8 link graph (`SCORED_AGAINST`); no new source | N8 |
| N10 `HIGH_PRESS` (الضغط العالي) (**design done 2026-11-25**: 08 §20, DEC-89 Pending; **data and contract done 2026-11-25**: `kb/press.py`, dev-0016, `WEBSOCKET.md` §8c, 07 §5.4, ADR-0027 Accepted; **backend done 2026-11-25**: `press_cards`/`player_facts`, `PlayerFactsQuery`, rules, dealer, runner, bot, e2e vs bot; **mobile data layer done 2026-11-26**: the `games/high_press/` module, a `test_live` battle vs bot; next: screens, 08 §20.9 step 5) | stacked constraint cards with a pot; «أثبت!» makes the last stacker name a player who fits them all | a player facts table: nationality, position, birth year, clubs, leagues, honours from finals with lineups (all in the knowledge base); the Ballon d'Or later | design (build order in 08 §20.9) |
| N12 `RADAR` (الرادار) (**design done 2026-11-30**: 08 §22, `WEBSOCKET.md` §8d, 07 §5.4, DEC-93 Pending, ADR-0034 reopened 2026-12-11, DEC-109: API-Football may feed it) | hide a player for the opponent and hunt yours at the same time; each typed guess returns six tiles (nation, position, birth year, Champions League titles, World Cup status, Ballon d'Or) computed from player facts | radar profiles on the player facts: Champions League titles from finals with lineups plus a curated winners table crossed with dated spells for older careers, World Cup status from Fjelstul, a hand-curated Ballon d'Or table; bundle `dev-0017` | N10 (player facts) |
| N13 `EXCLUSIVE` (انفرادة) (**design done 2026-11-30**: 08 §23, `WEBSOCKET.md` §9b, DEC-94 Pending), rooms of 3 to 8 | everyone writes 3 names of the captain's list in secret; a right name scores only when nobody else in the room wrote it; «قريتك» reads a friend | the `AUCTION` lists, plus tournament squads, honour winners and winning coaches; bundle `dev-0017` | P8a (rooms) |
| N14 `WHO_HOLDS` (مين معاه؟) (**built 2026-12-04**, backend, data and mobile screens, PR #211: 08 §24, `WEBSOCKET.md` §9c, DEC-97 Pending, ADR-0038 Accepted), rooms of 3 to 8, plays alone | each player picks a secret famous footballer meeting 2 conditions and reveals 1; a 5 s ticker flips tiles across the table; guess rivals (+3, wrong = 4 s lock), survive all 7 tiles (+2), 15 points = ★ and counters reset; host ends the room | reuses `RADAR` pool lines (`contentGameType: "RADAR"`), `RadarProfilesIndex`, and `PressFactsIndex`; no new bundle data (`dev-0017`+) | N12 (`RADAR` profiles) |
| N15 `FORGED` (BLUFF بلَف, was مضروبة) (**built 2026-12-05**: data (`dev-0020`), backend, mobile screens and the Play tab; 08 §26, `WEBSOCKET.md` §8f, DEC-99 Pending), exactly 2 players | each player forges one name on a real match card for the opponent and checks the card forged for them, both at once; two tools (a clean bluff, a lens) | complete match cards from the D.3 tables (`core.match`, `core.goal`, `core.lineup_slot`): knockout matches of the big European cups since 2013 with mostly famous starters (72 complete cards, 36 lines, in `dev-0019`; 08 §26.6 says what limits it) | D.3c/d |
| N16 `SIEGE` (الحصار) (**built 2026-12-05**: 08 §25, `WEBSOCKET.md` §8e, 07 §5.8/§5.10, DEC-100 Pending; data + `dev-0019`, backend rules/runner/bot/e2e, REST client, mobile data layer + `test_live` vs bot; next: mobile screens once `Siege*.dc.html` artboards exist), 1v1 | 5×5 board of clubs + 4 question kinds (`UCL_WINNER`, `BALLON_DOR`, `WORLD_CUP_WINNER`, `LEAGUE_GOALS`); opposite corners; pick an orthogonal neighbour and name a fitting player (no repeats per battle); every turn closes 1 cell until one player is trapped | press cards (`club:*`), radar profiles, plus Wikidata `P1351`/`P1350` club league goals (`core.career_spell`); bundle `dev-0019` | N12 (`RADAR` profiles) |

- **Between N4 and N5: never repeat a question (DEC-44, decided 2026-11-19).** Battles skip every question a player was shown, not only those of their last 20 battles, and refill from the ones seen longest ago when the bank is short (03 §4.3, 08 §5.4). The same fact in two different questions waits for D.3e fact keys.
- **Exit per phase:** the game can be walked through message by message from `08`; its bot plays it; a dev bundle with generated content imports and plays end to end; every open rule is config plus a Pending DEC.

### P8 — Private battle rooms

Split in three PRs (2026-11-21), in this order:
- **P8a rooms (built 2026-11-21):** the lobby below, players per game type (08 §18.1, with `VAULT` and `THREAD` open to 2..`maxPlayers`), and the host's difficulty filter.
- **P8b `IMPOSTER` (built 2026-11-23, backend, data and mobile data layer):** 08 §18 (DEC-58 rules chosen 2026-11-21, as built in §18.8), its generator and the clue check. Not built: report and mute tools (needed before strangers), screens.
- **P8c topics:** topic tags in the generator and the bundle, `GET /v1/battle-topics`, the topic filter (ADR-0020, DEC-64). Design 2026-11-24: 07 §5.9 (topic list in `data/config/topics.toml`, `core.club_league`, tagging per game), 08 §8.1 (storage, selection, counts, `INVALID_TOPICS`). Build steps: KB club leagues + tagging in every generator → bundle topics + import (`questions.topics`, `question_topics`) → selection filter + room `topics` + `GET /v1/battle-topics` + e2e → mobile data layer → docs as built + bundle `dev-0015`. **Built 2026-11-24** (backend and mobile data layer, as built in 08 §8.1); DEC-64 defaults behind config, still Pending.
- **P8d segments (الفقرات, ADR-0025, 08 §19; owner 2026-11-24; built 2026-11-24, backend and mobile data layer, as built in 08 §19.7), built before P8c:** a battle is a list of segments, one game each. Random matchmaking: one queue, segments drawn from a pool. Rooms: the host picks the games and their question counts. Result by place points per segment (DEC-87). Build steps: segment model + place points (domain, spec) → engine runs segments + snapshot + migration → matchmaking one queue + draw from the pool + bot → rooms `segments` + start checks + e2e → mobile data layer + regenerated client → docs as built.
- **P8e invites (design 2026-11-27, ADR-0029, 03 §3.6; product owner; in-app invites and room links built 2026-11-27, backend, links site and mobile data layer; the site is not published yet):** room links `https://<links host>/r/<code>` on GitHub Pages during development (App Links first, iOS universal links with the Apple account), in-app invites to friends over the socket (`battle_room_invites`, `room:invite`, `GET /v1/me/room-invites`), friends' online status in `social` with a setting to hide it (DEC-91). Open rules in DEC-90 and DEC-91, built with their defaults behind config. Build steps: invites table + send, list, decline, join marks accepted + `RoomInviteSent` + e2e → presence sets + `GET /v1/me/friends/online` + `PATCH /v1/me/privacy` → `inviteUrl` + the GitHub Pages site (`assetlinks.json`, `404.html`) → mobile data layer, foreground socket, the `/r/:code` route, regenerated client → docs as built. **Step two:** push notifications for invites through Firebase Cloud Messaging (a `notifications` module consuming `RoomInviteSent`).

- `battle_rooms` + members; topic and difficulty filters set by the host (ADR-0020, DEC-64); code generation; create/join/leave/remove/start/close endpoints; lobby pushes (`room:*`); host transfer; rematch back to `LOBBY` (DEC-42); idle timers + backstop sweeper; block checks on join; join rate limits.
- **Exit:** concurrency tests (last seat, join vs start, double start); blocked user gets `ROOM_NOT_FOUND`; room survives an API restart and returns to `LOBBY`; two `maxPlayers` configs work (DEC-38); a room with 3 or more players plays a full battle and a rematch.

### P9 — MOTM (replaced, 2026-12-03)
- The community vote is dropped (ADR-0037). Man of the Match is a prediction pick, built in **D.4d** below.

### D.4 — Match details data (design: `architecture/09-match-details.md`, 2026-12-03) ✅ built 2026-12-03
- **D.4a** match facts (venue, live minute, events, team stats, lineups with grid and ratings): provider port, mock + API-Football adapters, storage, live sync.
- **D.4b** `GET /v1/matches/{id}/timeline`, `/lineups`, `MatchDetail` fields.
- **D.4c** `GET /v1/matches/{id}/preview`: head-to-head, form, table (mock, football-data.org, API-Football).
- **D.4d** MOTM pick: opens with the lineups, locks at kickoff, winner = top rating; `GET /v1/matches/{id}/motm`.
- **M2 details screen** in four states from the canvas.
- **Exit:** with the mock provider every section of the four artboards shows real API data; with football-data.org the pre-match sections do; e2e covers the MOTM lock at kickoff.

### P10 — Private leagues
- Leagues, members, invites (code), competitions (PREDICTIONS first, then BATTLES), `LeaguePolicy`, league leaderboard from the ledger.
- **Exit:** league ranking matches a manual ledger sum under both counting policies (DEC-20).

### P13 — Sponsored monthly cup (after launch; ADR-0033, DEC-82, DEC-83)
- **Why after launch:** a cup needs at least 32 active players a month, and a sponsor pays for an audience. Built once the monthly `BATTLES` board is full.
- **P13a Leaderboard prize work:** closing jobs, `FINALIZED` after the grace window (DEC-28), `leaderboard_snapshots`, tie-breaks for prize ranks (DEC-23).
- **P13b Push notifications:** module `notifications`, FCM behind a port (free), device tokens, opt-out; the app registers its token.
- **P13c Cup:** module `tournaments` (qualifiers from the snapshot, entry confirmation, bracket, best-of-3 ties, evening windows, walkovers), battle mode `TOURNAMENT` (two given users, no queue, no bot, no leaderboard points), `BattleCompleted` → bracket advance (idempotent), admin commands.
- **P13d Sponsors:** module `sponsorships` (name in both languages, logo, colours, prize text, dates), cup branding in the API, official rules page (K-07).
- **Mobile M6:** cup screens (bracket, my next tie, winner screen with the sponsor), push handling.
- **Exit:** a 32-player dev cup runs from a frozen snapshot to the final with simulated players, including no-shows on both sides and a disconnect mid-tie; nobody outside the snapshot can enter; cup battles leave the leaderboard unchanged; a cup without a sponsor still runs.

### P11 — Facebook + X sign-in
- Adapters + account linking UX endpoints; verify current provider API constraints first.
- **Exit:** linking rules tested (no auto-merge, last-identity protection).

### P12 — Production hardening
- Rate limit tuning, app attestation for sign-in and battles (optional), backups, metrics dashboards, load test of leaderboard pages, matchmaking and concurrent battles, deployment scripts, licence/attribution screen, account deletion end-to-end, security review.
- **Exit:** checklist in `06-cross-cutting.md` §1.1 fully satisfied; restore-from-backup drill done.

### H — Hardening for 300k players (product owner, 2026-12-11; ADR-0043)

From the code and data audit of 2026-12-10. Each wave is one or more PRs; agents work in disjoint folders (CLAUDE.md §7.2).

- **H1 correctness (wave 1):** backend fixes (Egyptian big teams offered, `account.status` checked on HTTP and sockets, bad cursors → 400, missing indexes, no scan or write per `GET /prediction-week`, one account read per request); data fixes (UCL winners 2014–2025, footballers only by occupation, clean Arabic labels and aliases, RADAR gaps, bundle `dev-0026`); mobile runtime fixes (Mines shader loop, PlayHome `saveLayer`, clock ticker scope, prediction stepper debounce and errors, socket events after close) and removal of the unused `predictions/` and `football/` features.
- **H2 leaderboards at scale (wave 2):** bulk projection writes, the Redis rank index with rebuild and drift check, k6 load test; next to P3.3 and the M2 points screens.
- **H3 battles on several instances (wave 3):** checkpoint per round and drain on deploy, Socket.IO Redis adapter with owner leases and command forwarding, matchmaking in Redis with Lua, k6 with 10k sockets; then round-runner tests before removing their duplication; remove the unused `SINGLE_CHOICE` (tables and parser; `CAREER` and `WHO_IS_PLAYER` stay switched off, DEC-88, DEC-98).
- **H4 content (wave 4):** every prompt in Egyptian Arabic, Arabic plurals, short club names, HEX letters, LINEUP and FORGED topics, bigger GRID and IMPOSTER pools; `bundle.py` split.
- **Repo:** golden PNGs move to Git LFS after H1's mobile PR.

## Mobile track (Flutter, `apps/mobile`)

Each mobile phase starts once the backend phase it consumes is merged. The API contract is already written, so screens can be built against it with mocked responses even earlier.

### M0 — Mobile foundation (after P0)
- Decided in ADR-0014: Flutter latest stable pinned with `fvm`, Riverpod, go_router; the application id is deferred (DEC-52, placeholder until R2). Prompt: `docs/prompts/mobile-m0-foundation.md`. `flutter create` in `apps/mobile`; dev/prod flavors; Arabic + English with RTL; generated REST client from the backend `openapi.json`; secure token storage; error mapping from problem+json `code`; path-filtered CI (`flutter analyze`, tests).
- **Exit:** app runs on an Android emulator against the local backend, `/health` call works, RTL layout verified. iOS: the project is scaffolded, but running it needs macOS (the owner develops on Linux), so the iOS check moves to the first time a Mac or a macOS CI runner is available, before R2.
- **Done (2026-11-11):** PR #21. Flutter 3.38.5 pinned with `fvm`; Android exit verified, iOS check still pending (needs macOS).

### M1 — Sign-in and profile (after P1)
- Google sign-in, refresh rotation, sessions list, profile and privacy settings, account deletion.
- **Exit:** sign in → kill the app → reopen still signed in; refresh reuse forces sign-out.
- **Design:** ADR-0017 (refresh rotation on the client, Google sign-in, re-authentication), agent prompt `docs/prompts/mobile-m1-sign-in.md`.
- **Done (2026-11-11):** PRs #29 (design) and #30. Exit verified on an Android emulator against the local backend, including a refused refresh signing out. Not done yet: privacy settings (an M1 prompt non-goal), Google sign-in on a device (needs the owner's OAuth clients), iOS (needs macOS).

### M1.5 — Data layer before screens (ADR-0019)
- No new UI. Data and application code for every backend feature already merged: profile fields, football, predictions, and the `/battles` socket (clock, commands with typed text answers, state reducer). M2 and M3 screens build on it.
- **Exit:** each feature has tested repositories and use cases, and a run against the local backend reads matches, submits a prediction and plays a battle against the bot without a screen (the catalog download was removed by ADR-0021).
- **Exit check, automated:** `fvm flutter test test_live` (`apps/mobile/test_live/README.md`) runs the data layer against the local backend: REST through every repository (profile, sessions with device sign-out and logout, token refresh, account deletion, football, a prediction, friends, blocks, directory, leaderboards, play-state, a question report), one battle against the bot for `BUZZER`, `CAREER`, `WHO_IS_PLAYER`, `GRID`, `MINES`, `AUCTION`, `VAULT` and `HEX` (rock-paper-scissors, burying and the detector, bids, all-in, proofs and steals, vault lockouts and leaks, hex races and the clear included), `battle:resync` after a dropped socket (mid-round, during rock-paper-scissors, during burying, during bidding, after a vault try, during a hex race), and a resume through play-state.

### M1.6 — Clean architecture (ADR-0028, Accepted 2026-11-26)
- A pure refactor before any new screen: `domain/` (freezed models, repository interfaces), `data/` (services, mappers, repository implementations) and `presentation/` (Riverpod view models, views) in every feature; battles split into `engine/`, `lobby/` and one module per game behind a `GameModule` registry routed by `gameType`. No contract or behaviour change.
- **Steps (one PR each):** (1) guard rails: the import-rule and file-length tests with shrink-only allowlists, `freezed` added, shared models to `core/`, `AppError` without dio; (2) `football` as the template feature, then account, predictions, social, leaderboards, home, server status and settings; (3) battles `engine/`, `lobby/` (rooms moves in) and the registry; (4) the games, one per commit, HIGH_PRESS first; (5) docs as built and learn cards.
- **Status (2026-11-26):** steps 1 (#113) and 3-5 for battles done: `engine/`, `lobby/`, 12 game folders (14 registered game types) with HIGH_PRESS, the registry and its test, tests and `test_live` split by module (ADR-0028 "As built"). Step 2 has `football` and `account` (use cases over ports for the session, the app language and Google sign-in). Left: the template on predictions, social, leaderboards, home, server status, settings and splash (21 folder, 1 import and 5 file-length allowlist entries), then freezed for the 11 older round states.
- **Status (2026-11-27):** step 2 done for every feature (#122 social, settings and server status; #124 predictions, leaderboards, home and splash); the re-export shims they left were deleted in the review. The folder and import allowlists are empty; three orchestrator test files are still over 200 lines (`interceptors_test`, `token_refresh_test`, `rest_checks_live_test`).
- **Exit:** `flutter analyze`, `flutter test` and `test_live` pass; both allowlists are empty (no Dart file over 200 lines, no layer or feature rule broken).

### M2 — Matches, predictions, leaderboards (after P3 + P4)
- Fixtures by date and competition, prediction editor locked by server `predictable` + `serverTime`, own history with scores, the four leaderboard periods, my rank.
- **Exit:** full predict → simulate match → see points and rank flow on a device.

### M3 — Quiz battles UI (after P6) — CORE
- Socket client per `WEBSOCKET.md`: matchmaking screen with bot fallback, battle screen with server-synced countdown, round results, placements, bot label, reconnect and resync, `GET /me/play-state` resume.
- **Exit:** two devices play a full battle; airplane mode for 5 seconds mid-round recovers via resync; a bot battle shows the bot badge.
- **Games UX pass (product owner, 2026-12-11, branch `feat/m2-games-ux`, `docs/design/games-ux-pass.md`):** one game per pass. Pass 1: the screens every battle shares (the «نكمل» hold strip and its text bug, a mirrored top bar, the commentator, match found), البازر (smooth question flow, buzzer press, right and wrong feedback, club crests in answers), and the setup and lobby screens (competition logos, level icons, matchday lobby). The next pass takes the next game.

### M4 — Friends and private rooms (after P7 + P8)
- User search, friend requests, blocks, friends' predictions; create room, share code, lobby, host start, rematch.
- **Exit:** three devices play a room battle started from a shared code.

### M5 — MOTM and leagues (after P9 + P10)
- MOTM voting screen with window countdown and results; league create/join/leaderboard.
- **Exit:** vote inside the window; a league ranking matches the backend.

## Release track

### R1 — Real football data provider (blocker for any public release)
- Mock data is useless in production. Choose a provider (DEC-45), implement its `FootballDataProvider` adapter, sync jobs, and attribution screen. Check its licence for commercial use before writing code.
- **Exit:** a real matchday syncs fixtures and results automatically; predictions score from real results.

### R2 — Store release
- Accounts: Google Play (one-time fee) and Apple Developer (yearly fee). Privacy policy and terms pages; official prize rules (risk K-07); store listings in Arabic and English; app icons and screenshots.
- Production deploy (P12 checklist), crash reporting with a free tier, backups verified.
- **Google Play closed test:** new personal developer accounts must run a closed test with a minimum number of testers (currently 12) for 14 days before production access. Plan the calendar time; verify the current rule when registering.
- **Exit:** app approved on both stores; staged rollout started.

**Zero budget ends at release.** Unavoidable costs: store accounts, a server, a domain, and backups. No SMS: phone sign-in was removed (ADR-0012).

## Release scope (Decided 2026-11-07, DEC-46)

**v1.0 contains everything:** P0-P12, Track D, M0-M5 (plus Facebook/X screens in the mobile sign-in flow), R1, R2. Consequences:
- R1 must also deliver timely **lineups** for MOTM candidates (DEC-27), not only fixtures and results. This is the riskiest release dependency (K-02).
- Google, Facebook and X sign-in ship at launch (DEC-26, ADR-0012), with username + password beside them (ADR-0031; phase 2 adds a verified optional email for password reset). No Sign in with Apple (DEC-48); the iOS review risk is K-12 (App Store guideline 4.8).

## Order of work and rough effort

Estimates are **focused working days for one developer using coding agents**, including tests. At 5 focused days per week, v1.0 (everything) is roughly **5-6 months**.

| Stage | Phases (in order) | Focused days |
|---|---|---|
| A. Foundation | P0, M0 | 5-8 |
| B. Predict (submit only) | P1, M1, P2, P3.1 | 13-19 |
| C. Quiz battles (core) | P5, P6 (with the generic ledger + battles board), M3, P7, P8, M4 | 32-45 |
| C2. Predictions scoring | P3.2, P3.3, P4 for the predictions board, M2 | 10-14 |
| Parallel content | Track D (start during stage B; keep going until launch volume, K-09) | 10-15 |
| C3. New game types (before P8) | D.3, N0-N7 | 35-50 |
| D. Rest of the product | P9, P10, M5, P11 (+ Facebook/X in the app) | 14-22 |
| E. Release v1.0 | R1 (fixtures, results, lineups), P12, R2 | 12-20 + 14 days closed test |

## Deferred (Future)
Notifications (except room invites, P8e step two), activity feed, share cards for X, achievements, skill rating for matchmaking and bots, admin dashboard, prize fulfillment, real football data provider, multi-instance WebSockets, semantic dedup with local embeddings.
