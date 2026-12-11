# 03 — Workflows

Each workflow lists steps, transaction boundaries, race conditions and edge cases. Open rules reference `DECISIONS.md` and stay configurable.

---

## 1. Prediction workflow

### 1.1 Match state machine (owned by `football`)

```mermaid
stateDiagram-v2
  [*] --> SCHEDULED
  SCHEDULED --> SCHEDULED: kickoff time changed
  SCHEDULED --> LIVE: kickoff reached / provider says started
  SCHEDULED --> POSTPONED
  SCHEDULED --> CANCELLED
  POSTPONED --> SCHEDULED: rescheduled (new kickoff)
  POSTPONED --> CANCELLED
  LIVE --> FINISHED: provider final whistle (ended_at set)
  LIVE --> ABANDONED
  FINISHED --> FINISHED: result corrected (result_version++)
  ABANDONED --> SCHEDULED: replay scheduled
  FINISHED --> [*]
  CANCELLED --> [*]
```

Two implementation rules: a provider polled too rarely can go from `SCHEDULED` straight to `FINISHED`, which is treated as passing through `LIVE` (both events fire). A match first seen already finished publishes only `MatchScheduled`, because it was never open to predictions or votes.

Predictability rule (Confirmed: editable until kickoff): a prediction may be written **only if** `status = SCHEDULED AND kickoff_at > now()` (DB clock) at write time. The `LIVE` transition is not required for locking; the timestamp comparison alone locks. This removes any dependence on a job running exactly at kickoff.

### 1.2 Steps

```mermaid
sequenceDiagram
  participant U as User
  participant API as PredictionsController
  participant UC as SubmitPredictionUseCase
  participant DB as PostgreSQL
  participant W as Worker
  U->>API: PUT /v1/matches/{id}/prediction {picks}
  API->>UC: command(userId, matchId, picks, requestId)
  UC->>UC: validate picks shape vs active prediction config (DEC-03)
  UC->>DB: BEGIN
  UC->>DB: conditional upsert (match SCHEDULED AND kickoff_at > now(), FOR SHARE)
  alt 0 rows
    UC-->>API: PREDICTION_LOCKED (409)
  else ok
    UC->>DB: replace prediction_picks; insert prediction_revisions(revision)
    UC->>DB: COMMIT
    UC-->>API: 200 {prediction, revision}
  end
  Note over W,DB: later: provider/simulator marks match FINISHED (outbox MatchFinished)
  W->>DB: ScoreMatchPredictionsUseCase(matchId, result_version)
  W->>DB: page predictions, compute PredictionScorer(picks, result, ruleSet) → prediction_scores
  W->>DB: outbox PredictionsScored(matchId, ruleSetId)
  W->>DB: points handler: upsert point_entries (supersede older revisions)
  W->>DB: leaderboards handler: increment entries for affected periods
```

1. **Retrieve match:** `GET /v1/matches/{id}` returns `kickoffAt`, `status`, `predictable` (computed server-side) and `serverTime`. The client may show a countdown but the server decides.
2. **Submit:** `PUT /v1/matches/{id}/prediction` (idempotent by nature: same body twice = same state).
3. **Validate:** DTO shape → domain validation (Decided, DEC-03: exactly one `EXACT_SCORE` pick; the outcome is derived from it; score bound from `PREDICTION_MAX_GOALS`, DEC-51).
4. **Save:** a single transaction: conditional upsert of `predictions` (the statement in `02-database.md` §5), replace `prediction_picks`, append `prediction_revisions`.
5. **Edit:** same endpoint; revision increments. A no-op edit (identical picks) returns 200 without a new revision (compare with the last snapshot).
6. **Lock:** implicit at `kickoff_at`. `MatchStarted` only drives UX and visibility, not correctness.
7. **Match completion:** football applies the provider update (`FINISHED`, `ended_at`, score), increments `result_version`, writes outbox `MatchFinished`.
8. **Result ingestion:** provider updates are applied with optimistic concurrency (`version`) and ignored if `provider_updated_at` is older than the stored value (out-of-order protection).
9. **Score calculation:** a worker job per (matchId, result_version, ruleSetId) pages predictions (1,000 at a time), runs the pure `PredictionScorer`, upserts `prediction_scores`. Idempotent by PK.
10. **Leaderboard update:** `PredictionsScored` → `points` records/supersedes ledger entries → `PointsRecorded` → `leaderboards` increments `leaderboard_entries` for every affected period.

### 1.3 Transaction boundaries

| Boundary | Contains | Why |
|---|---|---|
| T1 submit | prediction upsert + picks + revision | Atomic user intent; lock check and write in one statement |
| T2 match update | match row + outbox event | Event exists iff state changed |
| T3 scoring page | `prediction_scores` for one page | Small transactions; whole job is idempotent and resumable |
| T4 ledger | `point_entries` insert + supersede + outbox `PointsRecorded` | Ledger and its notification are atomic |
| T5 leaderboard | `leaderboard_entries` increments for one batch | Rebuildable projection; failure = retry or rebuild |

No transaction spans modules except through the outbox. Scoring 50k predictions never holds one huge transaction.

### 1.4 Race conditions and how they are handled

| Race | Handling |
|---|---|
| Edit arrives at 19:59:59.900 for a 20:00 kickoff, processed at 20:00:00.050 | Decided by DB `now()` = **transaction start**. If the transaction started before kickoff, it is accepted: the request reached the server before kickoff, which is the fair interpretation. Clients get `serverTime` to avoid last-second surprises |
| Two concurrent edits from two devices | Both serialize on the `(user_id, match_id)` unique row; last commit wins; both are recorded as revisions with increasing numbers. Optional `If-Match: <revision>` lets a client detect it overwrote another device (Recommended, not required) |
| Kickoff moved **earlier** while a user edits | The provider update takes `FOR UPDATE` on the match row; the prediction statement takes `FOR SHARE`. They serialize, so a prediction is never accepted against a stale kickoff |
| Duplicate submit (client retry) | PUT is idempotent; an identical body creates no new revision |
| Result corrected while the first scoring job is still running | Jobs are keyed by `result_version`; the ledger supersedes lower revisions, so the latest version always wins regardless of completion order |
| Scoring job crashes halfway | Re-run: `prediction_scores` upserts by PK; ledger idempotent by unique key |

### 1.5 Edge cases (policies are Pending; recommended defaults behind config)

| Case | Options | Recommended default |
|---|---|---|
| Kickoff time changed later (DEC-24) | (a) keep predictions, extend the edit window; (b) reset predictions | (a) The window simply follows `kickoff_at`, no data change |
| Postponed, no new date (DEC-24) | (a) keep predictions until rescheduled or cancelled; (b) void now | (a) Keep; void if not rescheduled within N days (N configurable) |
| Postponed and rescheduled | (a) carry predictions over, editable again until the new kickoff; (b) void and require new predictions | (a) |
| Cancelled | Void (`status=VOID`), supersede any ledger entries with zero | Void |
| Abandoned mid-match | (a) void; (b) wait for replay; (c) score with the score at abandonment | (b), then (a) after N days |
| Delayed result | Nothing to do: scoring is triggered by `MatchFinished`, whenever it arrives. Leaderboard finalization waits a grace window (DEC-28) |
| Which score counts in knockout games (90' vs extra time vs penalties) | Configured in the prediction rule set (`resultBasis`) | **Decided (DEC-02):** regular time + extra time, penalty shootouts excluded |

### 1.6 The prediction week, offered matches and the weekly double (design 2026-12-06, ADR-0039)

The player does not predict every match. The server offers a few big matches and shows them in a fixed week.

**The week (DEC-103, DEC-15).** Saturday 00:00 to Friday 24:00 in `Africa/Cairo`, the same week as the weekly leaderboard; the leaderboards period calendar computes it (the only place with timezone logic). The **window** the player sees runs from the start of the week that holds today to the end of tomorrow:

| Today (Cairo) | Window |
|---|---|
| Saturday | Saturday, Sunday (last week is gone) |
| Wednesday | Saturday … Thursday |
| Friday | Saturday … Friday, and next week's Saturday |

Past days of the window show results and the player's own predictions; today and tomorrow are open until each kickoff. Matches after tomorrow are neither listed nor predictable.

**Offered matches (DEC-102).** Rules in `config/predictions/offered-matches.json`:
- A competition entry says how it offers: `KNOCKOUT_OR_BIG_TEAMS` (Champions League: every knockout match, a league-phase match when a big team plays) or `BIG_TEAMS` (domestic leagues), with an optional `topOfTable` N (England: 6).
- A **big team** is on the fixed list (identified by provider refs, `Team.externalRefs`) or sits in the top N of its league table now (`competition_standings`). Big status is global: a top-6 Premier League team makes its Champions League league-phase matches offered too.
- A match is **knockout** when its round is not a league phase or matchday (football decides this from `round_label`).
- Once offered, a match stays offered (`prediction_offered_matches`, one row per match with the reason: `KNOCKOUT`, `BIG_TEAM`, or `MANUAL` for a match offered by hand, which only the development showcase seeder does today). The table changing later never removes a match someone may have predicted.
- Offering is evaluated lazily: listing the week and submitting a prediction both run the rules over the window's matches that are still `SCHEDULED` and insert the new rows (`ON CONFLICT DO NOTHING`). No job is needed, and the same answer comes out whichever request runs first.

**Submit guard.** `PUT /prediction` also refuses a match that is not offered or not in the window: `409 MATCH_NOT_OFFERED`. The kickoff lock (§1.1) is unchanged.

**Weekly double (DEC-104).** One prediction per week counts double. `PUT /prediction` takes an optional `isDouble`:
- `true`: this match becomes the double of the week of its kickoff. A double already set on another match of that week moves here, unless that match has kicked off (`409 DOUBLE_ALREADY_USED`).
- `false`: removes the double if it is on this match. Omitted: no change.
- One row per (user, week) in `prediction_doubles`, written in the submit transaction; the old doubled match is checked with the database clock, like the kickoff lock. A later kickoff change does not move the double to another week.

**Scoring (DEC-01, DEC-95, P3.2).** The highest tier counts: exact score 10, right winner and goal difference 4, right winner 2, otherwise 0 (a draw is a winner). The double multiplies these points by `doubleMultiplier` (2). A right MOTM pick adds 5, not doubled. All values live in the `PREDICTION` rule set, so a second config can prove nothing is hard-coded.

---

### 1.7 What P3.2 builds: scoring and ledger points (design 2026-12-11)

Rules (decided): exact score 10, right winner and goal difference 4, right winner only 2, wrong 0; only the highest tier counts and a draw is a winner (DEC-01). The weekly double multiplies the score points by 2 (DEC-104). A right Man of the Match pick adds 5, co-winners included, never doubled (DEC-95). The score is regular time plus extra time, penalty shootouts excluded (DEC-02); `matches.home_score` and `away_score` already hold exactly that.

- **Rule set `PREDICTION`** in `scoring_rule_sets`, written with `predictions:activate-rule-set config/scoring/prediction.json` (same shape as the battle command). The predictions module validates the config: `{ tiers: { exactScore, winnerAndGoalDifference, winnerOnly, wrong }, doubleMultiplier, motmPick }`. No active rule set: nothing is scored and a warning is logged; `predictions:score-match <matchId>` scores it later.
- **Pure scorer** (`predictions/domain`): `scorePrediction(predicted, finalScore, motmWinnerIds | null, isDouble, rules) → { tier, scorePoints, motmPoints | null, points }`. `motmPoints` is null while the Man of the Match is not decided, 0 for a wrong or missing pick or `NO_RESULT`.
- **One job scores a match at its current state:** `ScoreMatchPredictions(matchId)`, on queue `predictions`, triggered by `MatchFinished`, `MatchResultCorrected` and `MatchFinalFactsStored` (new football event, written once when the finished match's final facts are stored, so the ratings are final), and by `predictions:score-match <matchId>`. It reads the match from `FootballQuery`, never from the event payload, so events arriving out of order score the latest state. A match that is not `FINISHED` with a score scores nothing. Corrections reuse the rule set of the match's first scoring, so a rule change never rescores silently.
- **One transaction per page of 1,000 `ACTIVE` predictions** does both writes: it upserts `prediction_scores` (`prediction_id, match_result_version` → `match_id, rule_set_id, tier, score_points, motm_points, points, is_double, calculated_at`) and records the ledger through the points facade `RecordPredictionPoints`. So a score and its points are never out of step. (No `PredictionsScored` event and no pull handler: predictions already depends on points for the rule set, and `points → predictions` would be a module cycle, which `depcheck:boundaries` refuses.)
- **Ledger entries:** one per non-zero part, category `PREDICTION` (the MOTM points feed the PREDICTIONS board too, so category `MOTM` stays unused): source `PREDICTION_SCORE` or `PREDICTION_MOTM`, `source_id` = the prediction, `source_revision` = the match result version, `occurred_at` = the match's `ended_at`, `context` = `{ matchId, tier, isDouble }`. Current entries of older result versions of the same predictions are superseded in the same transaction, then `PointsRecorded` names the affected users and the existing projection updates the boards. A rerun inserts nothing (unique source key).
- **Why rescoring is safe:** every run writes absolute values keyed by the result version, so retries, duplicates and late events change nothing, and the newest version always wins.
- **Ties (DEC-23):** `tiebreak_1` on the PREDICTIONS board = the number of current `EXACT_SCORE` entries in the period; `tiebreak_2` = the earlier `last_scored_at` ranks higher.
- **API:** the prediction returned by `GET /v1/matches/{id}/prediction` and the prediction week gains `score: { points, breakdown: { tier, scorePoints, motmPoints, isDouble }, ruleSetVersion } | null`.
- **Not in P3.2:** voiding and carry-over (P3.3, DEC-24), `GET /v1/me/predictions` history (P3.3), rescoring after a rule set change, `MatchEndTimeCorrected` moving points to another period.

### 1.8 What P3.3 builds: voiding and the prediction history (design 2026-12-11)

Rules (DEC-24, decided; N = 7 days): keep predictions when the kickoff moves; carry them over when a postponed or abandoned match is rescheduled; void them when the match is cancelled, or when it is still `POSTPONED` or `ABANDONED` N days after its kickoff.

- **What voiding does.** In one transaction per page of 1,000: the predictions become `VOID`, and the points facade `VoidPredictionPoints` supersedes every current ledger entry of those predictions (`PREDICTION_SCORE`, `PREDICTION_MOTM`) and writes `PointsRecorded` for the affected users, so the boards drop the points. A voided prediction keeps its picks and revisions (history), shows `status: "VOID"` and `score: null`. Voiding twice changes nothing.
- **When.** `MatchCancelled` → the `predictions` queue voids the match at once (subscriber `predictions.void-cancelled-match`). An hourly worker job `predictions.void-stale-matches` finds matches with `status IN ('POSTPONED','ABANDONED') AND kickoff_at < now() - interval N days` that still have `ACTIVE` predictions and voids them (N from config `PREDICTION_VOID_AFTER_DAYS`, default 7; the database clock decides, ADR-0009). The match's `kickoff_at` is the kickoff it was postponed or abandoned from; a rescheduled match is `SCHEDULED` again and never matches.
- **Carry-over needs no code.** A rescheduled match is `SCHEDULED` with a new `kickoff_at`, so the existing lock rule (03 §1.1) reopens editing until the new kickoff, and scoring runs on its `MatchFinished` as usual.
- **A voided prediction can be submitted again** if the match becomes predictable later (rescheduled after the N days): the submit's conditional upsert sets `status = 'ACTIVE'` and adds a revision.
- **The weekly double on a voided match** stays where it is and earns nothing; moving it after a void is not decided (`TODO(DEC-104)`).
- **Scoring and voiding race:** both take the per-match advisory lock of 03 §1.7 (`predictions:score:{matchId}`), and scoring only reads `ACTIVE` predictions, so a match is never scored and voided at the same time, and a late `MatchFinished` for a voided match scores nothing.
- **History API:** `GET /v1/me/predictions?status=upcoming|settled&limit=&cursor=` (API.md §6.4). `upcoming`: `ACTIVE` predictions of matches not finished yet, kickoff ascending. `settled`: predictions of finished matches and `VOID` ones, kickoff descending. Each item is the match summary plus the prediction (`PredictionDto` with `score`). Keyset cursor on `(kickoff_at, prediction id)`; one query per page with the lateral score join of 03 §1.7, reading at most `limit + 1` rows of one user (index `predictions(user_id, match_id)` from the unique key; add `matches(kickoff_at)` only if EXPLAIN asks for it).
- **Not in P3.3:** notifications about a voided match, moving the double after a void.

## 2. MOTM workflow

### 2.1 Poll state machine

```mermaid
stateDiagram-v2
  [*] --> PENDING: MatchFinished received
  PENDING --> OPEN: now >= opens_at (immediately = ended_at)
  OPEN --> OPEN: end time corrected (closes_at recomputed)
  OPEN --> CLOSED: now >= closes_at (delayed job or sweeper)
  CLOSED --> FINALIZED: aggregation stored, winners set
  PENDING --> CANCELLED: match cancelled / no candidates
  OPEN --> CANCELLED: match result voided
```

### 2.2 Steps

1. **Match completion:** `MatchFinished(matchId, endedAt)` is consumed by `motm`.
2. **Open voting:** create `motm_polls` with `ended_at_basis = endedAt`, `opens_at = endedAt`, `closes_at = endedAt + 1 hour` (Confirmed), candidates from `match_squad_players` (A-08), `aggregation_strategy` from the active config, status `OPEN`. Schedule a BullMQ delayed job `motm.close` at `closes_at` (jobId = `motm-close:{pollId}:{closes_at}`). If the event is processed late (worker was down), the window is still anchored at `ended_at`, so lateness does not extend voting.
3. **Accept votes:** `PUT /v1/matches/{id}/motm/vote {playerId}`. Validations: user status active (verified-account requirement is DEC-07), candidate belongs to the poll (FK), the window is checked inside the SQL statement with DB `now()`.
4. **Duplicates:** PK `(poll_id, user_id)`. If changes are disallowed (DEC-05 option), use `ON CONFLICT DO NOTHING` and return `MOTM_ALREADY_VOTED`; if allowed, update and increment `change_count`.
5. **Close:** the delayed job runs `CloseMotmPollUseCase`: `UPDATE motm_polls SET status='CLOSED' WHERE id=$1 AND status='OPEN' AND closes_at <= now()` (idempotent). A **sweeper** every minute closes overdue polls in case a delayed job was lost.
6. **Aggregate:** the `MotmAggregationStrategy` selected by `aggregation_strategy` (DEC-04) computes the tallies and winners (tie policy DEC-04b: possibly several winners). Store `result` and `winner_player_ids`, status `FINALIZED`, outbox `MotmResultFinalized`.
7. **Related points:** if MOTM picks exist in predictions (DEC-08), `predictions` consumes `MotmResultFinalized` and scores the `MOTM` pick type; if voters earn points, `points` records them. Both are switched off until decided.

### 2.3 Edge cases

| Case | Handling |
|---|---|
| `ended_at` corrected while the poll is OPEN | Recompute `closes_at = new ended_at + 1h`; if the new `closes_at` is in the past, close immediately; re-schedule the close job (new jobId) |
| `ended_at` corrected after FINALIZED | Recommended: do not reopen; log and keep the result (DEC-29) |
| Match result voided/cancelled after finalization | Poll `CANCELLED`; ledger entries superseded |
| Vote request at closes_at ± milliseconds | DB `now()` decides; the API returns `MOTM_VOTING_CLOSED` |
| No candidates (provider had no squads) | Poll `CANCELLED` with reason; surfaced in logs/metrics |
| Anonymous vs visible votes (DEC-06) | The API never exposes individual votes by default; only aggregates after close. Revealing own vote to self is always allowed |

---

## 3. Quiz battles: getting players into a battle

Quiz battles are the **only** quiz mode and a core feature (ADR-0010): real-time football trivia against other players, any time. No Daily Quiz, no solo mode, no async play.

### 3.1 Entry points

| Entry | Participants | Battle `mode` | Notes |
|---|---|---|---|
| Random matchmaking | 2 humans (1v1) | `MATCHMAKING` | FIFO in MVP (DEC-37) |
| Bot fallback | 1 human + 1 bot | `MATCHMAKING`, `has_bot = true` | When no human is found within `botFallbackAfterMs` (DEC-39) |
| Private room | 2..`maxPlayers` humans (DEC-38) | `ROOM` | Friends join with a code; the host starts; rematches in the same room (DEC-42) |

All three end in the same battle engine (§4). Per-mode differences in points are rule-set values (DEC-41), never code branches.

Every battle also has a **game type** (`BUZZER`, `CAREER`, `WHO_IS_PLAYER`, `GRID`; ADR-0015). In matchmaking the player picks it, and each game type has its own queue (DEC-59). In a room the host picks it. The game's mechanics run inside the engine as game rules: `08-battle-games.md`.

**Play access (ADR-0016):** joining matchmaking (§3.3 step 1) and starting a room battle (§3.4 step 6) are the only two ways to start playing. A future limit (free matches, membership) is checked there and nowhere else.

### 3.2 One activity per user

A user is in at most one of: the matchmaking queue, a room, a battle. The guard is a Redis key `act:{userId}` written with `SET NX`, holding `QUEUE:<ticketId>`, `ROOM:<roomId>` or `BATTLE:<battleId>`. Joining anything while the key exists returns `PLAYER_BUSY` (with the current activity, so the client can navigate there). Room members keep the `ROOM` guard while their room plays a battle. On API boot, the guard is rebuilt from Postgres (open rooms, live battles); queue tickets are rebuilt from Redis.

### 3.3 Random matchmaking with bot fallback

1. **Join:** `POST /v1/battles/matchmaking { gameType }` or WS `matchmaking:join { gameType }`. Acquire the activity guard; add a ticket to the Redis sorted set `mm:queue:{gameType}` (score = server enqueue time) with details in `mm:ticket:{ticketId}` (`userId`, `gameType`, `locale`, `enqueuedAt`). Reply `matchmaking:queued { queuedAt, botFallbackAt }`. A game type that is switched off in config answers `GAME_TYPE_UNAVAILABLE`.
2. **Matcher loop** (API process, every `matchmaking.tickMs`, once per game type queue): it reads the oldest tickets, pairs them oldest first while skipping players who blocked each other (from P7), and takes each pair in one Lua script only if both are still queued (03 §7.1; compatibility rules: DEC-37; MVP = any). The two players' content must be available in both their locales. **Multi-instance (ADR-0043, §4.5):** API instances coordinate through a short-TTL Redis leader lock (`mm:matcher:lock`) so normally one instance drives the tick, while the atomic Lua scripts (`TAKE_PAIR_IF_BOTH_QUEUED`, `TAKE_QUEUED_BEFORE`) guarantee a ticket can never be paired twice even across a lock handover. Startup MUST NOT wipe `mm:*` or `act:QUEUE:*`, because live peers hold active tickets during a rolling deploy.
3. **Bot fallback:** a ticket waiting `≥ botFallbackAfterMs` is removed atomically and gets a battle with a bot (§3.5).
4. **Bots disabled** (DEC-39 option): after `queueTimeoutMs`, emit `matchmaking:timeout` and release the guard.
5. **Leave:** `DELETE /v1/battles/matchmaking` or `matchmaking:leave` removes the ticket. If the Lua removal returns 0, the ticket was already matched and the client receives `battle:found` instead (leave and match race; the atomic removal decides).
6. **Ghost tickets:** when a user's last socket disconnects while queued, their ticket id is added to a Redis sorted set `mm:ghosts` with score `now + queueDisconnectGraceMs` (removed if they reconnect on any instance). The matcher sweeps expired ghost tickets atomically, so ghost expiry survives restarts and works across instances without in-memory timers.
7. **Battle creation:** §4.3 step 1.

### 3.4 Private rooms

```mermaid
stateDiagram-v2
  [*] --> LOBBY: host creates (code issued)
  LOBBY --> LOBBY: members join / leave / are removed; host transferred
  LOBBY --> IN_BATTLE: host starts (≥ 2 members)
  IN_BATTLE --> LOBBY: battle ends (rematch allowed, DEC-42)
  LOBBY --> CLOSED: host closes / last member leaves / idle timeout
  IN_BATTLE --> CLOSED: battle ends and no members remain
  CLOSED --> [*]
```

1. **Create:** `POST /v1/battle-rooms { gameType }` (`Idempotency-Key`). The host can change the game type while the room is in `LOBBY` (`PATCH /v1/battle-rooms/{roomId}`), so friends can play different games in rematches. Acquire the guard. Generate the code with a CSPRNG: 6 characters from a 31-symbol alphabet without look-alikes (`23456789ABCDEFGHJKMNPQRSTUVWXYZ`, about 887 million codes). Insert the room; on a unique conflict with a live room, regenerate (at most 5 tries). Snapshot the room config (`maxPlayers`, round count, timers: DEC-38/31/32). The host is the first member.
2. **Share:** the client shares the code or the room link `inviteUrl`, or invites friends from inside the app (§3.6).
3. **Join:** `POST /v1/battle-rooms/join { code }` (code is trimmed and upper-cased). In one transaction:
   - Lock the room with `SELECT … FOR UPDATE` where `code = $code AND status <> 'CLOSED'`.
   - Check that it is `LOBBY`, not expired, and below `maxPlayers` (count of members with `left_at IS NULL`).
   - Check that the caller has no block in either direction with any active member (`SocialQuery.isBlocked`). A block answers `ROOM_NOT_FOUND`, so blocks stay invisible.
   - Upsert the member row (clear `left_at`) and push `last_activity_at` / `expires_at` forward.

   Joining a room you are already in returns `200` with the room (idempotent). After commit: acquire the guard and emit `room:updated` to the room channel.
4. **Live lobby:** on join, the gateway adds all of the user's sockets to channel `room:{roomId}`. On every (re)connect, it reads `act:{userId}` and re-adds them. `room:resync` returns a fresh snapshot.
5. **Leave / remove:** a member leaves (`left_at`, guard released). The host can remove a member while in `LOBBY`; that user gets `room:removed`. If the host leaves, the earliest-joined remaining member becomes host. If the last member leaves, the room is `CLOSED` (`EMPTY`). **In the app (PO, 2026-11-30):** going back from the lobby leaves the room; a member just leaves, the host is asked and then closes the room for everyone (`HOST_CLOSED`), so nobody waits in a room its host left. The API's host transfer stays for a host who leaves another way.
6. **Start:** `POST /v1/battle-rooms/{roomId}/start` (host only). In one transaction: lock the room; require `LOBBY` and at least 2 active members (`ROOM_NOT_ENOUGH_PLAYERS`); require a member count the game type allows (`players: { min, max }` per game type, 08 §18.1: the duels exactly 2, `IMPOSTER` at least 4 → `GAME_TYPE_PLAYER_COUNT`); set `IN_BATTLE` and `current_battle_id`; create the battle with every active member as a participant (§4.3 step 1). A repeated start (double tap) returns the same battle id.
7. **After the battle:** the room returns to `LOBBY` (rematch, DEC-42 default) with `current_battle_id = NULL`. Members who left during the battle are removed. If no members remain, the room becomes `CLOSED`.
8. **Idle expiry:** in the MVP the API process owns room timers (in-memory, rebuilt on boot from `IX (status, expires_at)`), so it can close the room and emit `room:closed { reason: "IDLE" }` to connected members. A worker sweeper closes overdue rooms in the database as a backstop; clients see the closed state on their next request or resync. With several API instances, the worker can emit through `@socket.io/redis-emitter`.

**Built 2026-11-21 (P8a), and where it differs from the steps above:**
- **The guard comes first:** create and join claim `act:{userId}` = `ROOM:<roomId>` before the transaction, and release it when the transaction refuses (learn/backend/undo-a-step-that-already-happened.md). Room members keep `ROOM` while they play; matchmaking players move from `QUEUE` to `BATTLE`.
- **Start:** the locked transaction marks the room `IN_BATTLE` with the new battle id and commits; then the engine creates the battle with every member (no bot, the room's level, `mode: ROOM`). If that fails (`NOT_ENOUGH_CONTENT`), the room goes back to `LOBBY`.
- **Leaving during a battle** also forfeits it; the last member out of a battle closes the room when the battle ends.
- **Idle close:** the API's in-memory timers, rebuilt at boot; rooms left `IN_BATTLE` by a previous process go back to `LOBBY`. The worker backstop sweeper is not built (single instance).
- **Not built yet:** `Idempotency-Key` on create (a second create answers `PLAYER_BUSY`), the per-IP and hourly join limits, `topics` (P8c).
- **Events** go to each member's sockets with the envelope `{ roomId, version, serverTime, type, data }`; `version` grows with every change.

Race conditions:

| Race | Handling |
|---|---|
| Two players join for the last seat | The room row lock serializes them; the second gets `ROOM_FULL` |
| Join arrives while the host starts | Start holds the same lock; the late join sees `IN_BATTLE` and gets `ROOM_NOT_IN_LOBBY` |
| Host double-taps start | Second call sees `IN_BATTLE` and returns the existing battle id |
| Someone guesses codes | About 887M codes, live only while a room is open; join attempts are rate limited per user and IP (`API.md` §7); failed attempts are counted in metrics |

### 3.5 Bots

1. **When:** only from matchmaking fallback (DEC-39), one bot per battle. Never in rooms (not requested; would be a new decision).
2. **Profile:** chosen from config (DEC-43), with skill values per game type (for example how early it buzzes and how often it is right, per difficulty), plus a localized display-name pool. Stored on the participant (`bot_profile`, `bot_display`).
3. **Per round:** the bot strategy of the game's mechanic decides what the bot does and when (`08-battle-games.md` §3.3). The engine schedules those decisions as timers that send the **same** commands humans send (`round:buzz`, `round:answer`, `grid:claim`), with `participantId` and no `clientMsgId`. A wrong bot answer is a real entity of the right kind from the catalog.
4. **Lifecycle:** ready immediately; never disconnects; its score and placement are shown like anyone's; it never gets ledger entries.
5. **Disclosure:** every payload carries `kind: "BOT"` and the UI always shows a bot badge (Decided, DEC-40).
6. **Determinism:** randomness comes from a `RandomSource` port. Tests seed it with the battle id, so a bot battle replays identically.

### 3.6 Inviting friends: room links, in-app invites, online status (P8e, design 2026-11-27)

A friend gets into a room in one of three ways, and all three end in the same join (§3.4 step 3): typing the code, opening a room link, or accepting an in-app invite. **Product owner, 2026-11-27:** in-app delivery first, push notifications right after; links hosted on GitHub Pages during development; friends see who is online, with a setting to hide it. Architecture: ADR-0029. Open rules: DEC-90 (invites), DEC-91 (online status).

**Room links**

1. **Shape:** `https://<links host>/r/<code>`, for example `https://the-game22027.github.io/r/K7M2QX`. The host is configuration (`ROOM_LINK_BASE_URL` on the backend, the `roomLinkHost` manifest placeholder in the Android build), so the production domain later is a config change. The app never builds a link: it shares `inviteUrl` and only reads the `/r/<code>` path of links it opens. `BattleRoom` gains `inviteUrl`, so the app shares the link the server builds.
2. **The site** is static files in the organization's `the-game22027.github.io` repository (GitHub Pages serves an organization site only from that repository, and `/.well-known/` must sit at the root of the host):
   - `/.well-known/assetlinks.json`: Android App Links, one entry per flavor's application id and signing key fingerprint, so Android opens `/r/*` in the app without asking.
   - `/.well-known/apple-app-site-association`: iOS universal links. It needs the Apple developer team id, so iOS links wait for the developer account; Android comes first.
   - `404.html` as the fallback page: GitHub Pages has no routing, so every `/r/<code>` path lands there. It shows the code in large letters and the store links, for a friend who does not have the app yet.
   - A `.nojekyll` file, so GitHub Pages publishes the `.well-known` folder.
3. **In the app (built 2026-11-27, data layer):** a go_router route `/r/:code`; the router's redirect hands the code to `RoomLinkViewModel`, which joins once the player is signed in and keeps the server's refusal code for the screen. Signed in → join by code → the lobby. Signed out → the code is kept, the player signs in, then joins. A refused join shows what the server said (`ROOM_NOT_FOUND`, `ROOM_FULL`, `ROOM_NOT_IN_LOBBY`, or `PLAYER_BUSY` with a way to the current activity).
4. **The link holds only the code:** no user id and no token. Opening the link is the same as typing the code, so the existing join rate limits and block checks cover it.

**In-app invites** (`battles` owns the table `battle_room_invites`, 02 §4)

1. **Send:** `POST /v1/battle-rooms/{roomId}/invites { userIds }`, by any member, while the room is in `LOBBY` with a free seat (`409 ROOM_NOT_IN_LOBBY` / `ROOM_FULL`). At most `rooms.invites.maxPerRequest` ids per request, rate limited per user. Each id gets its own result, so one bad id never fails the others:
   - `INVITED`: a new `PENDING` row, expiring after `rooms.invites.ttlMs`.
   - `ALREADY_INVITED`: a live invite from this room exists. Nothing is sent again, so a friend cannot be spammed.
   - `ALREADY_MEMBER`.
   - `NOT_AVAILABLE`: not a friend of the inviter (`SocialQuery.areFriends`), or a block in either direction with any active member, or a deleted account. One answer for all of these, so a block stays invisible (§7.1).
2. **Deliver (step one, in the app):** after the commit, the server emits `room:invite { invite }` to the invitee's user channel (every socket the invitee has open). The app shows the invite as a banner wherever the player is.
3. **Waiting invites:** `GET /v1/me/room-invites` lists the caller's `PENDING` invites that have not expired and whose room is still open, newest first. An invitee who had the app closed sees them on the next open.
4. **Accept:** the app joins with the invite's `code` through the existing `POST /v1/battle-rooms/join`. The join marks the caller's pending invites to that room `ACCEPTED` in the same transaction, so nothing new is needed for accept.
5. **Decline:** `DELETE /v1/me/room-invites/{inviteId}` → `204`, status `DECLINED`. Repeating it, or declining someone else's invite, also answers `204`, so the call is idempotent and leaks nothing. The inviter is not told (DEC-90).
6. **End of an invite:** expiry (`expires_at`, read as expired on every query), or the room closing or starting a battle. Then the server emits `room:invite-cancelled { inviteId }` to the invitee, so a banner on screen disappears. Rows are marked `EXPIRED` lazily when they are read, so no timer is needed.
7. **A busy invitee** (in the queue, another room or a battle) still receives the invite. Accepting answers `PLAYER_BUSY` as today, and the app offers to leave the current activity first.
8. **Step two, push notifications:** the send writes an outbox event `RoomInviteSent { inviteId, roomId, inviterId, inviteeId, expiresAt }` in the same transaction. A future `notifications` module consumes it and sends a push through Firebase Cloud Messaging (free) only when the invitee has no socket open. Step one already writes the event, so step two adds a consumer and changes no table.

**Built 2026-11-27 (in-app invites), and where it differs from the steps above:** `RoomInviteService` sends, lists and declines; the send locks the room row like a join, so an invite and a start never cross. Overdue rows are marked `EXPIRED` when the room sends again, and the room's pending rows when it closes or starts (`UPDATE … RETURNING`, so each ended invite is reported once). `BattleRoom` and `RoomInvite` carry `inviteUrl`, built from `ROOM_LINK_BASE_URL`.

**Online status** (`social` owns it: Redis only, no table)

1. **What a friend sees:** `ONLINE` when the player has the app open in the foreground with a connected socket, otherwise `OFFLINE`. No "last seen" time, and no "playing now" in step one (DEC-91).
2. **App behaviour:** the app keeps the `/battles` socket open while the player is signed in and the app is in the foreground, not only on battle screens. It closes the socket after `backgroundDisconnectAfter` in the background. This open socket also delivers in-app invites. An idle Socket.IO connection costs one small heartbeat every 25 s.
3. **Recording:** the gateway's `handleConnection` and `handleDisconnect` call `PresenceFacade.recordSocketConnected(userId, socketId)` and `recordSocketDisconnected(userId, socketId)` on `social`. This uses the existing `battles → social` edge, so no new dependency is added. Under multi-instance deployment (ADR-0043), each socket is tagged with its owning `instanceId` (`presence:{userId}` stores `instanceId:socketId` members, indexed in `inst:sockets:{instanceId}`), and each API instance refreshes a heartbeat key `inst:hb:{instanceId}`. Boot never runs a global `presence:*` wipe; instead, a dead instance's stale entries are ignored/reaped once its heartbeat expires.
4. **Reading:** `GET /v1/me/friends/online` → `{ items: PublicUser[] }` lists the caller's friends who are online and do not hide it. The app calls it when the invite sheet opens and on pull to refresh. Nothing is pushed live (DEC-91), so a connect does not fan out to every friend.
5. **The setting:** `user_privacy_settings.show_online_status`, default `true`, changed with `PATCH /v1/me/privacy { showOnlineStatus }` (owned by `users`, read through `UsersFacade`). Off: the player always looks offline to everyone. Recommended (DEC-91): the rule works both ways, like WhatsApp. A player who hides their status does not see their friends' status either, and gets `{ items: [], hidden: true }`, so the app can explain why the list is empty.
6. **Blocks:** never visible, because a block removes the friendship (§7.1) and only friends are listed.

---

## 4. Battle engine workflow (all modes)

### 4.1 Roles of WebSocket vs PostgreSQL vs Redis

| Component | Responsibility | Not responsible for |
|---|---|---|
| **WebSocket (Socket.IO)** | Low-latency delivery of commands/events, presence, acks, lobby pushes | Durability, ordering guarantees, exactly-once |
| **Battle engine (in-memory, API process)** | Authoritative state machine and timers for the battles it owns, including bot timers | Survival across restarts on its own |
| **PostgreSQL** | Durable record of rooms, battles, participants, rounds, answers, results; recovery source | Real-time fan-out |
| **Redis** | Matchmaking queue and tickets, ghost deadlines, activity guard, battle ownership leases, per-round checkpoints, Socket.IO Redis adapter and owner command forwarding (ADR-0043) | Source of truth for rooms or results |

### 4.2 Battle state machine

```mermaid
stateDiagram-v2
  [*] --> WAITING_READY: participants formed, battle + rounds persisted
  WAITING_READY --> IN_PROGRESS: all ready, or ready deadline with ≥ 2 ready (non-ready dropped)
  WAITING_READY --> CANCELLED: ready deadline with < 2 ready
  IN_PROGRESS --> IN_PROGRESS: round n closes → round n+1 starts
  IN_PROGRESS --> COMPLETED: last round closed
  IN_PROGRESS --> COMPLETED: only one active participant left (others forfeited)
  IN_PROGRESS --> ABANDONED: no active human left / unrecoverable server failure
  COMPLETED --> [*]
  CANCELLED --> [*]
  ABANDONED --> [*]
```

In a 1v1, "≥ 2 ready" means both, so a missing player cancels the battle. A bot counts as a participant but cannot keep a battle alive alone.

### 4.3 Steps

1. **Battle creation:** in one transaction, insert `battles` (`mode`, `game_type`, `has_bot`, `room_id`, config snapshot of that game type, active BATTLE rule set), all `battle_participants` (humans + optional bot), and `battle_rounds` with **pre-selected content ids** of that game type. Every participant gets the same content in the same order. Selection uses `ContentSelector.pick`:
   - `gameType` and `count = roundCount` of that game type (DEC-31);
   - only questions available in every participant's locale;
   - skipping every question any human participant has already been shown (DEC-44, query in `02-database.md` §4.8). When the bank cannot supply enough unseen ones, the missing rounds are the questions they saw longest ago (`ContentSelector.pickContentIdsInGivenOrder`), played after the fresh rounds, and a warning is logged;
   - balancing difficulty and category per config.

   The engine registers the battle in memory and sets `owner_instance_id`. Each human's guard becomes `BATTLE:<id>` (room members keep `ROOM`).
2. **Readiness:** human sockets join channel `battle:{id}` and emit `battle:ready` (that socket becomes the *active socket*). Bots are ready at once. At `ready_deadline_at`, non-ready participants are dropped (`forfeited_at`). The battle starts if at least 2 participants remain, otherwise `CANCELLED` (no points).
3. **Round start:** for round n the engine sets `started_at` (server clock), persists it, loads the content (server side only) and hands it to the game rules, which emit `round:start` and then reveal or deal what the game shows (`08-battle-games.md` §3). The engine carries out the rules' effects: emit, schedule or cancel a timer, record an action, end the round.
4. **Player commands:** `round:buzz`, `round:answer`, `grid:claim`, `grid:skip` from humans; the same commands from bot timers. The engine first checks what every game shares: the battle is `IN_PROGRESS`, `roundNo` is the current round, the sender is an active participant (active socket for humans), the `clientMsgId` is new. Then the game rules decide the rest and return effects or a rejection code. **One battle's commands and timer firings are processed one at a time, in arrival order**, which is what makes "first buzz wins" exact. Accepted actions are persisted to `battle_round_actions` in that order (`action_no`), and the sender gets the ack `{ clientMsgId, accepted, code? }`. Typed answers are checked by entity id on the server (`AnswerChecker`, `08` §5.3).
5. **Round close:** when the game rules end the round (correct answer, no winner, grid line, draw). The engine persists `closed_at`, `winner_participant_id`, `end_reason` and emits `round:result` with the full reveal and the running scores. Every server event carries a per-battle monotonically increasing `seq`.
6. **Scoring:** each round's points come from the game rules (per game type config, DEC-33); `BattleScorer` totals them and `PlacementCalculator(scores, tieBreakConfig)` gives placements (ties share a placement; DEC-33). `outcome` is derived from placement.
7. **Completion:** in one transaction, write participants' `score`, `placement`, `outcome`; compute each human's **ledger points** from the rule set's per-mode section snapshotted at creation (DEC-41: matchmaking vs human, vs bot, room; `08` §6.1); set battle `COMPLETED`; write outbox `BattleCompleted` (participants with `score` and `points`, plus `questionResults` for stats). Then emit `battle:completed`, release guards (or return the room to `LOBBY`). `score` is the in-game number players see; `points` is what reaches the ledger (0 for rooms and bot battles: Decided, DEC-41).
8. **Disconnects:** on a human's last socket disconnect, set `disconnected_at`, start the reconnect grace timer (DEC-32), and emit `player:disconnected { participantId, graceUntil }`. The battle keeps running: the player just does not buzz, a held buzz runs out, a grid turn times out. When grace expires, the player forfeits (`forfeited_at`, last placement) and `player:forfeited` is emitted. With one active participant left the battle completes (`end_reason = FORFEIT`); with no active human left it is `ABANDONED`. Forfeit points policy: DEC-33.
9. **Reconnection:** the client reconnects with a valid token and emits `battle:resync { battleId, lastSeq }`. The engine replies with a full snapshot (current round, deadline, players, scores, own answers). Missed events are not replayed one by one; the snapshot is the source of truth.
10. **Duplicate, late, out-of-order messages:** a duplicate gets the same ack as the first (looked up by `clientMsgId`); a late command (after the round closed) gets `accepted: false, code: ROUND_CLOSED`; a late answer inside an open round gets `ANSWER_WINDOW_CLOSED` / `TURN_CLOSED`; a command for a future round is rejected (`ROUND_NOT_CURRENT`); a buzz while someone else holds it gets `BUZZ_TAKEN`.
11. **Client/server time sync:** `time:sync` returns `serverTime`; the client estimates `offset = serverTime − (t0 + rtt/2)` and renders countdowns from `deadlineAt`. The server never uses client timestamps for scoring.

### 4.4 Server restart / crash and multi-instance battles (H3, design 2026-12-11, ADR-0043)

ADR-0043 replaces the MVP single-process restart rule with multi-instance ownership, per-round checkpoints, and rolling deploys so a deploy or single-instance crash does not kill running battles:

1. **Instance identity and heartbeat.** Each API process generates an `instanceId` (UUID) at boot and refreshes `inst:hb:{instanceId}` in Redis (TTL `15s`, heartbeat every `5s`, configurable). Startup never wipes global Redis state (`mm:*`, `presence:*`, active battles owned by healthy peers).
2. **Battle ownership lease.** Every live battle has exactly one owner instance holding `battle:owner:{battleId} = instanceId` (TTL `15s`, renewed every `5s` alongside the instance heartbeat). `battles.owner_instance_id` stores the current owner for diagnostics. Renewals, releases, and handoffs use compare-and-set / compare-and-delete Lua scripts so a stalled process can never delete or overwrite a lease that another instance has taken over.
3. **Socket.IO Redis adapter (`@socket.io/redis-adapter`).** Every API instance attaches the Redis adapter using dedicated pub/sub clients. Emits to `battle:{id}`, `room:{id}`, and `user:{id}` cross instances transparently. Sticky sessions at the load balancer stay recommended for handshake efficiency, not for correctness.
4. **Command forwarding.** When a player's socket lands on instance A and emits a battle command (`battle:ready`, `round:*`, `grid:*`, `battle:resync`, …) for a battle whose lease belongs to instance B:
   - Instance A reads `battle:owner:{battleId}` and forwards `{ battleId, userId, socketId, event, payload, clientMsgId, replyChannel, correlationId }` to `battle:cmd:{instanceB}` over Redis pub/sub, awaiting an ack up to `battle.commandForwardTimeoutMs` (default `3000ms`).
   - Instance B runs the command through its serialized per-battle queue and publishes the ack back on `replyChannel`; instance A delivers that ack to the socket.
   - If the owner lease is absent (crash window), instance A either triggers immediate takeover (§4.4 step 6) or returns a retryable error code so the client resyncs without losing state.
5. **Per-round checkpoints.** At each durable boundary (`WAITING_READY → IN_PROGRESS`, `round:start`, `round:result`, segment switch, disconnect grace start, forfeit), the owner writes a versioned JSON snapshot to `battle:cp:{battleId}` (TTL `2h`) holding `seq`, segment/round indices, scores, participant active/forfeit/disconnect timestamps, deterministic bot RNG cursor, and the active round's resume payload. Individual keystrokes/buzzes are not round-tripped to Redis; the database (`battle_rounds`, `battle_round_actions`) remains the durable fallback if Redis is flushed.
6. **Crash takeover.** A sweeper guarded by a short Redis lock scans `WAITING_READY` / `IN_PROGRESS` battles in Postgres whose `battle:owner:{battleId}` key is absent. A healthy instance claims the lease (`SET battle:owner:{battleId} instanceId NX PX 15000`), updates `owner_instance_id`, restores `LiveBattle` from `battle:cp:{battleId}` (or Postgres fallback), resumes timers from the server clock, and broadcasts a fresh snapshot to `battle:{battleId}`. Battles that exceed their maximum wall-clock lifetime with no active humans are still marked `ABANDONED`.
7. **Rolling deploy drain (`SIGTERM`).** On `SIGTERM`:
   - `/health/ready` flips unhealthy immediately so the load balancer stops sending new traffic; the instance releases `mm:matcher:lock` and refuses new battle creations.
   - Existing owned battles continue running for up to `BATTLE_DRAIN_TIMEOUT_MS` (config, default `120000ms`, kept inside the orchestrator's `terminationGracePeriodSeconds`).
   - If battles remain active near the end of the drain budget, the instance writes a final checkpoint for each, releases `battle:owner:{battleId}` via compare-and-delete, and publishes `battle:handoff` so a healthy peer takes over immediately.
   - Connected sockets are closed cleanly so clients reconnect to a live peer and resync. Production runs at least 2 API instances; development still works unchanged with 1 instance.
8. **Room idle timers.** With 2+ instances, the worker's periodic sweeper closes overdue rooms in Postgres (`status <> 'CLOSED' AND expires_at <= now()`) and broadcasts `room:closed { reason: "IDLE" }` via `@socket.io/redis-emitter` (replacing in-memory per-API timers).
9. **Scale verification.** A k6 load test simulates 10,000 concurrent Socket.IO connections across 2–3 API instances with active battles and a rolling restart, asserting zero dropped battles and bounded command ack latency.

---

## 5. Leaderboard workflow

### 5.1 Period definitions (boundaries Pending: DEC-15/16/17)

| Kind | `period_key` | Boundary rule (configurable) |
|---|---|---|
| WEEKLY | ISO week `2026-W45` | Week start day + timezone from config (recommended: Monday 00:00 platform timezone) |
| MONTHLY | `2026-11` | Calendar month in the platform timezone |
| SEASONAL | `2026-27` | From the `seasons` list of the leaderboard config (DEC-17 pending, `DEV_ONLY` dates) |
| ALL_TIME | `all` | Never closes |

The period calculator is a pure domain function `(occurredAt, kind, tz, seasonCalendar) → periodKey`, heavily unit-tested around DST and year boundaries.

### 5.2 Score aggregation (Recommended MVP approach)

Options considered:

| Option | Pros | Cons |
|---|---|---|
| A. Compute on read from transactional data | Always consistent, no projection code | Expensive joins at every page view; does not scale for global boards |
| **B. Materialized projection in Postgres, updated asynchronously from the ledger, rebuildable** | Fast reads with one index scan, recalculation = rebuild, simple | Eventual consistency (seconds) |
| C. Redis sorted sets as primary | Very fast ranks | Second source of truth, persistence/rebuild complexity, memory |
| D. Event-sourced leaderboards | Full history | Complexity with no requirement behind it |

**Choose B + Redis rank index (§5.8, ADR-0043).** Postgres (`point_entries` → `leaderboard_entries`) stays the single source of truth; a rebuildable Redis sorted set per period serves O(log N) ranks and pages at 300k+ players.

Incremental update: on `PointsRecorded` (batch of entries), for each entry determine `periodKey`s for all kinds × categories it contributes to (Decided, DEC-18: `PREDICTIONS` and `BATTLES` only; prediction points feed the first, battle points the second), then:

```sql
INSERT INTO leaderboard_entries (period_id, user_id, points, last_scored_at, updated_at)
VALUES (...) ON CONFLICT (period_id, user_id)
DO UPDATE SET points = leaderboard_entries.points + EXCLUDED.points,
              last_scored_at = GREATEST(leaderboard_entries.last_scored_at, EXCLUDED.last_scored_at),
              updated_at = now();
```

Supersession sends a negative delta (old) and a positive delta (new). Idempotency: the handler records processed ledger entry ids per period in a small `leaderboard_applied_entries` set, or (simpler, Recommended) leaderboards are **recomputed per affected (period, user)** from the ledger: `SELECT sum(points) ... WHERE user_id = $u AND occurred_at in period AND superseded_at IS NULL` followed by an upsert of the absolute value. This is naturally idempotent and cheap with the `(user_id, category, occurred_at)` index.

### 5.3 Recalculation

- **Rebuild a period:** `DELETE` its entries, then `INSERT ... SELECT user_id, sum(points) ... GROUP BY user_id` from the ledger inside one transaction. Minutes at worst at launch scale.
- **Rule change:** activate a new rule set → recalculation jobs rescore → ledger supersession → affected periods rebuilt.
- **Closed periods:** CLOSED periods can still change until FINALIZED (grace window DEC-28); FINALIZED periods are frozen in `leaderboard_snapshots` (prize evidence). Corrections after finalization are an admin decision (logged).

### 5.4 Ties, query performance, pagination

- Tie-breaks are configured (DEC-23) and mapped into `tiebreak_1`, `tiebreak_2` (e.g., exact-score count, earliest `last_scored_at` inverted). Final fallback `user_id` keeps ordering deterministic.
- Rank display: dense or standard competition ranking is a product choice; computed with a window function on the page being read, or stored in snapshots.
- Pagination: **keyset** on `(points DESC, tiebreak_1 DESC, tiebreak_2 DESC, user_id)`; cursor = base64 of the last row's tuple. At 300k+ players, rank counts and page slices are served from the Redis sorted set index (§5.8, ADR-0043), falling back to this Postgres index only when a period's Redis index is cold or a cursor row moved.

### 5.5 Future expansion

New categories (e.g., MOTM accuracy) = new enum value + contribution mapping. League boards reuse the same ledger query with a user set.

### 5.6 What P6.5b builds

- **Calendar config** (`config/leaderboards.dev.json`, path in `LEADERBOARD_CONFIG_PATH`): `timezone` (`Africa/Cairo`, DEC-15/16), `weekStartsOn` (`MONDAY`), `seasons: [{ key, startsOn, endsBefore }]` (local dates, DEC-17). The file carries `devOnly` while the season dates are placeholders, and production refuses it. Seasons live in config instead of a `season_calendar` table: they are a tuning value, not data. Changing the timezone or week start later means rebuilding the boards.
- **Period keys:** `WEEKLY` is the ISO week of the week's first local day (`2026-W46`; with a Monday start it is the plain ISO week), `MONTHLY` is `2026-11`, `SEASONAL` is the season's `key`, `ALL_TIME` is `all`. A time outside every season belongs to no seasonal board. The period calculator is a pure domain function, using the built-in `Intl` time zone data, tested across Cairo's daylight saving changes.
- **Boards per ledger category:** `BATTLE` → `BATTLES`, `PREDICTION` → `PREDICTIONS`, `MOTM` → none (DEC-08).
- **Projection:** `PointsRecorded` → queue `leaderboards` → for each board and kind, every period from the one containing `occurredAtMin` to the one containing `occurredAtMax`: upsert the period row, then recompute each user's absolute sum from the ledger (`PointsQuery.sumPointsOfUsers`) and upsert it (delete the row when the sum is 0). One transaction holds an advisory lock per (board, user), taken in user id order, so two handlers for one player run one after the other and the last one reads every committed entry.
- **Ranking:** rows are ordered by `points DESC, tiebreak_1 DESC, tiebreak_2 DESC, user_id`, the index order. The tie-break columns stay 0 until DEC-23 picks their meaning (`TODO(DEC-23)`). The rank shown is standard competition ranking on points only: equal points share a rank (1, 1, 3), the recommended display default.
- **Status:** `OPEN` until `endsAt`, then `CLOSED`, derived from the server clock on read. Closing jobs, `FINALIZED`, snapshots and prizes come with the prize work (DEC-28/47); until then `leaderboard_periods.status` stays `OPEN`.
- **Endpoints** (`docs/api/API.md` §6.8): `category` is required (`BATTLES` or `PREDICTIONS`); the `PREDICTIONS` board stays empty until prediction scoring (P3.2). `periods` is computed from the calendar (the current period and up to 11 before it), so it needs no database. A malformed key or an unknown season is `404 PERIOD_NOT_FOUND`; a well-formed key with no points yet is an empty page. `/me` returns the player's rank and two rows on each side.

### 5.7 Live provisional board (deferred, DEC-108)

Not in v1.0: points appear after the final whistle. Kept here so the later build starts from a settled shape.

- **Three layers.** The ledger (`point_entries`, final points only, the source of prizes) and the final board (`leaderboard_entries`) stay as above. The live board is a third, provisional layer in Redis: the final board plus points from matches that are `LIVE`, or `FINISHED` and not yet in the ledger. It is never written to the ledger and never feeds a snapshot or a prize. Losing it costs one rebuild.
- **Buckets, not predictions.** A prediction's points depend only on its scoreline and the current score, and one match has a few dozen distinct predicted scorelines. On a score change the `PredictionScorer` scores each scoreline once (about 40 values per live match), not every prediction.
- **Ticks, not events.** A score change marks the board dirty; a worker rebuilds it at most once every few seconds (config), so several goals close together cost one rebuild. One SQL statement sums the final board's row and each live match's bucket points (times the weekly double) per user.
- **Absolute values, double buffered.** The result is written with `ZADD` (never `ZINCRBY`) into a new key, then `RENAME`d over the live key, so a reader never sees half a board and a retried tick changes nothing. A disallowed goal is just a new score: the next tick recomputes, nothing is undone.
- **Handoff to final.** A match carries the result version its ledger entries were written for; the tick counts the match as live until that is set, and reads the final board and the list of live matches in one `REPEATABLE READ` snapshot, so no point is counted twice.
- **Reads.** Clients on the ranking screen join a Socket.IO room per board and receive only `{ version }`; they refetch with a short random delay, and each version's first page is computed once and cached. The match screen gets the server's points per scoreline with the score event and shows the row for the player's own prediction.
- **Scope when built:** weekly and monthly boards only; seasonal and all-time update after the final whistle. MOTM is never live (ratings arrive after the match).
- **Needs:** a results feed polled about once a minute (a paid production adapter), an ADR, and a `WEBSOCKET.md` event.

### 5.8 Leaderboards at 300k scale: bulk writes and Redis rank index (H2, design 2026-12-11, ADR-0043)

Row-by-row upserts and correlated `COUNT(*)` subqueries fail at 300k players (a 200k-prediction match produces ~800k upsert queries, and a 50-row page around rank 200k scans ~10M index entries per request). H2 fixes both while keeping Postgres as the sole source of truth:

1. **Bulk projection writes (`UpdateLeaderboards` + `PrismaLeaderboardRepository`).**
   - Advisory locks for a batch of players are taken in one SQL round-trip in sorted user-id order: `SELECT pg_advisory_xact_lock(hashtext(k)) FROM unnest($1::text[]) AS k`.
   - `replacePlayerTotals` writes every updated player for a period in one bulk upsert (`INSERT INTO leaderboard_entries (...) SELECT * FROM unnest(...) ON CONFLICT (period_id, user_id) DO UPDATE SET points = EXCLUDED.points, tiebreak_1 = EXCLUDED.tiebreak_1, tiebreak_2 = EXCLUDED.tiebreak_2, last_scored_at = EXCLUDED.last_scored_at, updated_at = EXCLUDED.updated_at`) and removes zero-point players in one bulk `DELETE ... WHERE period_id = $1 AND user_id = ANY($2::uuid[])`. A 1,000-player batch costs 1–2 writes per period instead of 1,000.
2. **Redis sorted set index (`lb:zset:{periodId}`, `lb:member:{periodId}`, `lb:ready:{periodId}`).**
   - **Score:** `points` (exact integer within IEEE 754 safe-integer range).
   - **Member encoding** (fixed 66 bytes, lossless round-trip): `${encodeSigned14(tiebreak1)}:${encodeSigned14(tiebreak2)}:${invertUuidHex(userId)}`, where `encodeSigned14(v)` adds bias `10_000_000_000_000` (`1e13`) and zero-pads to 14 decimal digits (preserving signed descending order, including negative `-epochSec` in `tiebreak2`), and `invertUuidHex` maps each hex nibble `x → 15 - x` so ascending `userId` sorts descending in Redis. Under `ZREVRANGE`, Redis orders entries in exact `(points DESC, tiebreak_1 DESC, tiebreak_2 DESC, user_id ASC)` board order.
   - **Atomic post-commit sync:** after the Postgres transaction commits, the worker executes one Lua script per affected period that reads the player's previous member from hash `lb:member:{periodId}`, removes the old ZSET member if it changed, writes the new absolute score and member (`ZADD`, never `ZINCRBY`), and updates `lb:member:{periodId}` (or deletes both for zero-point rows). Because updates are absolute, retried BullMQ jobs are idempotent. If `lb:ready:{periodId}` is absent when a write arrives, the incremental sync is skipped (or triggers a full rebuild) so a partial key is never marked ready.
   - **Concurrent writers:** two projections of one player commit in order but can reach Redis in the other order (the `leaderboards` queue runs 4 jobs at a time), and a rebuild can swap in rows it read before a newer commit. So the sync runs in its own short transaction after the commit, takes an advisory lock per period, and reads the committed rows again before the script: whoever writes last has read every earlier commit. While a rebuild runs, the script also notes the players in `lb:changed:{periodId}`; the swap returns them and they are synced again.
   - **Redis down:** reads answer from Postgres and ask for no rebuild, because BullMQ's `add` stays pending until Redis is back and would hold the request. A cold index (Redis up, no `lb:ready`) asks for one without waiting for the queue.
3. **O(log N) reads (`LeaderboardQuery`).**
   - Reads check `lb:ready:{periodId}`. If present, Redis serves the query; if absent (cold Redis or flushed cache), the query falls back to Postgres and enqueues an async rebuild (single-flight lock per period).
   - **First page (`after == null`):** `ZREVRANGE lb:zset:{periodId} 0 limit WITHSCORES` (fetching `limit + 1` to compute `nextCursor`). Row 0 has `rank = 1`; each subsequent row keeps the previous rank when `points` equals the previous row's `points`, otherwise `rank = rowIndex + 1`.
   - **Cursor page (`after != null`):** encode `afterMember` from the validated cursor tuple. If `ZSCORE lb:zset:{periodId} afterMember == after.points`, read `idx = ZREVRANK lb:zset:{periodId} afterMember`, slice `ZREVRANGE (idx + 1) (idx + 1 + limit) WITHSCORES`, and run **one** `ZCOUNT lb:zset:{periodId} (firstRowPoints +inf` for row 0's standard competition rank (`1 + count`). Every later row on the page whose `points` drops below the previous row gets exact rank `(idx + 1) + offset + 1` with zero additional `ZCOUNT` calls. If the cursor row moved or vanished since the cursor was issued, fall back to the Postgres keyset query for that single request (read-only, replica-safe).
   - **Player rank (`/me`):** `HGET lb:member:{periodId} userId` → `ZREVRANK` → `ZREVRANGE max(0, idx - 2) (idx + 2) WITHSCORES` + one `ZCOUNT` for the top neighbour's points; all ≤ 5 rows get exact standard competition ranks in one pipeline.
4. **Rebuild and hourly drift check.**
   - **CLI rebuild (`leaderboards:rebuild-index [periodId]`):** streams `leaderboard_entries` by keyset into temporary keys `lb:zset:{periodId}:tmp:{runId}` and `lb:member:{periodId}:tmp:{runId}`, then atomically swaps them over the live keys (`RENAME`) and sets `lb:ready:{periodId} = "1"`. Readers never observe a half-built board.
   - **Hourly verification job (`leaderboards:verify-index`):** checks every active `OPEN` period (and recently updated `CLOSED` periods) by comparing Postgres `COUNT(*)` against `ZCARD`, plus checking top-N rows and a deterministic sample of ranks/totals. Any mismatch increments `leaderboard_index_drift_total`, logs structured details, and triggers an atomic rebuild for that period.
5. **Scale verification.** A k6 load test against a 300,000-row board measures p95 latency for page 1, deep pages around rank 200,000, and `/me`, plus a 10,000-player scoring burst through bulk projection writes.

---

## 6. Private league workflow

1. **Creation:** `POST /v1/leagues {name, competitions:[{mode, filters, startsAt}]}`; the creator becomes `OWNER`. League settings (max members, join policy) validated by domain from config (DEC-19/22).
2. **Join mechanism (DEC-19, options):** (a) invite code (`league_invites.code`, recommended MVP: shareable link works on X); (b) owner invites friends; (c) request-to-join with approval. The schema supports (a) now; (b)/(c) add a `league_join_requests` table later.
3. **Membership:** `league_members` with role and status; leaving keeps history (`LEFT`).
4. **Competition modes:** each `league_competitions` row has `mode` (`PREDICTIONS` or `BATTLES`), a window, and filters (which football competitions count; which battle modes count). Whether a league can have both at once is DEC-22; the schema allows it.
5. **League leaderboard:** `LeaderboardQuery.forUserSet(memberIds, window, category, filters)` aggregates **from the ledger** (no duplication of prediction/battle data): `SUM(points) WHERE user_id = ANY($members) AND occurred_at >= starts_at (or member joined_at, DEC-20) AND category = $mode AND context->>'competitionId' = ANY($filters)`. With league sizes in the tens to hundreds this is fast with the ledger index; add a projection only if measurements demand it.
6. **Permissions (DEC-22, default):** OWNER manages settings/invites/removals and can transfer ownership; ADMIN manages invites/removals; MEMBER views and leaves. Enforced by a `LeaguePolicy` domain service.

---

## 6b. Sponsored monthly cup (planned, P13; ADR-0033, DEC-82, DEC-83)

1. **Qualify:** when the monthly `BATTLES` period is `FINALIZED` (DEC-28), `tournaments` reads its snapshot and invites the top 32 (push + in-app). Each confirms within the entry window; an empty seat is offered to the next rank. Fewer than 8 confirmed → no cup that month.
2. **Draw:** seeded by snapshot rank into a bracket of 8, 16 or 32. The cup carries its sponsorship, if any.
3. **Play a round:** one round per evening window. For each tie, `tournaments` asks `battles` to open a `TOURNAMENT` battle for the two players; both get a push. Each player has a ready deadline (DB clock); a player who never gets ready loses by walkover; both absent → the higher seed goes through. A tie is best of 3 battles of different game types.
4. **Advance:** `BattleCompleted` (outbox) → the tie's score → the next tie when it is decided. The handler is idempotent on `battleId`. Disconnects inside a battle follow the normal grace rules (WEBSOCKET.md §6).
5. **Finish:** the final decides the winner; `TournamentFinished` records the champion and finalist for the prize (fulfillment stays manual, DEC-35).
6. **Never:** a bot in a cup battle, leaderboard points from a cup battle, or entry for anyone outside the snapshot.

## 7. Friends and prediction visibility

1. **Requests:** `POST /v1/friend-requests {userId}` → pending (partial unique index prevents duplicates in either direction). Accept creates a `friendships` row (low/high ordering) in the same transaction. Blocks prevent requests and visibility.
2. **Visibility policy** (`PredictionVisibilityPolicy`, the only place the rule lives):

```
canView(viewer, owner, match, ownerSettings, platformDefault):
  if viewer == owner → true
  if blocked(viewer, owner) → false
  if not areFriends(viewer, owner) → false            (Confirmed: friends only)
  return match.kickoff_at <= now                       (Decided, DEC-21: friends after kickoff)
```

Decided (DEC-21): friends see predictions only after kickoff, with no per-user setting in v1.0, because seeing friends' picks before kickoff enables copying in leagues (risk K-03). Every read path (`friends' predictions for a match`, `a user's prediction history`, future feed and share cards) must go through this policy and has its own integration test.

### 7.1 What P7 builds

**A block is invisible.** Every path answers a blocked user (either direction) exactly like an unknown one: `404 USER_NOT_FOUND`. Blocks are checked in both directions everywhere.

**P7a: friends, blocks, search** (module `social`; users search lives here too, because `users` cannot depend on `social`):

- **Send** `POST /v1/friend-requests { userId }` → `201` with the request.
  - The same request again (same direction, still pending) → `200` with that request: naturally idempotent. A generic `Idempotency-Key` store is not built yet.
  - The other player already asked you → `409 FRIEND_REQUEST_EXISTS`, with `requestId` in the problem details so the app can offer "accept".
  - Already friends → `409 ALREADY_FRIENDS`. Yourself → `422 CANNOT_TARGET_YOURSELF`. Unknown, deleted or blocked either way → `404 USER_NOT_FOUND`.
  - Two players asking each other at the same moment: the partial unique index lets one insert win; the other gets `409 FRIEND_REQUEST_EXISTS`.
- **Accept / decline** (addressee only) and **cancel** `DELETE` (requester only): someone else's or unknown → `404 FRIEND_REQUEST_NOT_FOUND`; no longer pending → `409 FRIEND_REQUEST_NOT_PENDING`. Each is a conditional update `WHERE status = 'PENDING'`, so accept and cancel racing cannot both win. Accept inserts the friendship in the same transaction and writes `FriendshipCreated`.
- **Lists:** `GET /v1/friend-requests?direction=incoming|outgoing`, `GET /v1/me/friends` (`{ user, since }`, newest first) and `GET /v1/me/blocks`, all keyset pages.
- **Unfriend** `DELETE /v1/me/friends/{userId}` → `204`, also when not friends; writes `FriendshipRemoved` when a row was removed.
- **Block** `PUT /v1/me/blocks/{userId}` → `204`, idempotent. In one transaction: the block row, the friendship removed, every pending request between the two cancelled, `UserBlocked` (and `FriendshipRemoved` if they were friends). **Unblock** `DELETE` → `204`, restores nothing.
- **A profile** `GET /v1/users/{userId}` → `PublicUser` + `relationship`: `SELF | NONE | FRIENDS | REQUEST_SENT | REQUEST_RECEIVED` (+ `requestId` for the last two).
- **Search** `GET /v1/users?query=` (2 to 50 characters, trimmed): username starting with the query, or display name containing it, both case-insensitive; active users only; never yourself or a block either way; ordered by display name, then id; keyset pages. A trigram index (`pg_trgm`) serves the display-name match.
- **Rate limits per user** (API §7): search 30 per minute, friend requests 30 per hour, from config (`RATE_LIMIT_USER_SEARCH_PER_MINUTE`, `RATE_LIMIT_FRIEND_REQUESTS_PER_HOUR`); `429 RATE_LIMITED` with `Retry-After`.
- **Events** (no consumers yet): `FriendshipCreated { userA, userB }`, `FriendshipRemoved { userA, userB, reason: UNFRIENDED | BLOCKED }`, `UserBlocked { blockerId, blockedId }`.

**P7b: prediction visibility and matchmaking:**

- `GET /v1/matches/{matchId}/predictions/friends` → friends' predictions for that match, only once kickoff has passed (before it: an empty page). `GET /v1/users/{userId}/predictions` → yourself: everything; a friend: only matches past kickoff; anyone else, or a block → `404 USER_NOT_FOUND`. Both read kickoff against the **database clock** in the query. `score` stays `null` until prediction scoring (P3.2).
- **The matcher skips blocked pairs:** it reads up to 50 of the oldest tickets without removing them, pairs them oldest first while skipping blocked pairs (`SocialQuery.findBlockedPairs`), then takes each pair in one script only if both tickets are still queued. Unpaired tickets never leave the queue, so a leave or the bot fallback always finds them (`learn/redis/peek-then-take.md`). A blocked pair that stays alone falls back to bots as usual.

**Not in P7:** cleanup on `UserDeleted` (nothing publishes it yet), the friends leaderboard, the activity feed (DEC-34), Arabic letter normalization in search.
