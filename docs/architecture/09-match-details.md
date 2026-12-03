# 09 — Match details: data, API and the Man of the Match prediction

Design for the match details screen (canvas page "التجديد ١": `DetailsNextUpcoming`, `DetailsNextLineups`, `DetailsNextLive`, `DetailsNextFinished`, `MatchDetailsWorld`; Midnight colours in "ثيم جديد": `MidDetailsNextUpcoming`, `MidMatchDetailsWorld`). Decided by the product owner on 2026-12-03: build the backend and the screen together, and Man of the Match becomes a prediction (ADR-0037).

## 1. What each state shows, and where the data comes from

| Section | States | Data | Source |
|---|---|---|---|
| Header: league emblem, name, round | all | competition, `roundLabel` | have it |
| Crests, names, kickoff, countdown | all | match, `serverTime` | have it |
| Venue | before | `venue` | provider (§3) |
| Your score prediction | before (edit), live/after (read) | prediction | have it |
| Head-to-head: last meeting, last 5 summary | before | provider head-to-head | new (§3) |
| Form: last 5 results, table position | before | our finished matches; provider standings | new |
| MOTM prediction (waiting, then lineup picker) | before | lineups | new (§6) |
| Friends who predicted | before (count), after (list) | friend predictions | have it |
| Live minute, scorers under the crests | live, after | `minute`, goal events | new |
| MOTM race (top ratings so far) | live | player ratings | new |
| Match events (goals, cards, subs) | live, after | events | new |
| Match stats (possession, shots, on target, corners) | live, after | team stats | new |
| Lineups on the pitch (formation, grid) | live | lineups with grid | new |
| Result of your prediction, points | after | prediction score | have it (scoring is P3.2) |
| Man of the Match, your MOTM pick | after | MOTM result | new (§6) |

A section without data is not drawn: no empty card, no fake numbers. Team colours for the world's lights are not in any source: the world uses `NightMatchColors.accent` for the home side and `NightMatchColors.rival` for the away side until a team colour exists.

## 2. Provider coverage

| Data | mock | football-data.org (free, dev) | API-Football (production) |
|---|---|---|---|
| Fixtures, results | yes | yes | yes |
| Venue | yes | no (`venue` is null on free) | yes |
| Live minute | yes | no | yes |
| Events, stats | yes (simulated) | no | yes |
| Lineups with formation, grid | yes | no | yes |
| Player ratings | yes | no | yes |
| Head-to-head | yes | yes (`/matches/{id}/head2head`) | yes (`/fixtures/headtohead`) |
| Standings | yes | yes (`/competitions/{code}/standings`) | yes (`/standings`) |

So in development the full screen is seen with the **mock** provider; football-data.org shows the pre-match part (head-to-head, form, table) on real matches.

## 3. Provider port (`FootballDataProvider`, 07 §2.1)

New methods; every adapter returns empty values for what it does not have, never throws for "not supported":

- `getMatchFacts(providerMatchId) → ProviderMatchFacts | null`: `{ venue, minute, events[], teamStats[], lineups[] }`. Events: `{ minute, extraMinute, teamRef, type: GOAL | OWN_GOAL | PENALTY_GOAL | MISSED_PENALTY | YELLOW | RED | SUBSTITUTION, playerName, relatedPlayerName }`. Team stats: `{ teamRef, key: POSSESSION | SHOTS | SHOTS_ON_TARGET | CORNERS, value }`. Lineups: `{ teamRef, formation, players: [{ player, role, shirtNumber, position, gridRow, gridColumn, rating }] }`.
- `getHeadToHead(providerMatchId, limit) → ProviderMeeting[]`: `{ kickoffAt, homeTeamRef, awayTeamRef, homeTeamName, awayTeamName, homeScore, awayScore, competitionName }`, newest first.
- `listStandings(competitionCode) → ProviderStanding[]`: `{ teamRef, position, points, playedGames }` (league tables only; a cup returns `[]`).

`getSquads` stays for the existing squad endpoint; its rows now also come from `getMatchFacts().lineups`.

## 4. When the worker asks (quota)

- **Main sync** (hourly, unchanged): fixtures, plus standings once per league competition per run (one call each), plus head-to-head once per match that kicks off within 7 days and has none stored.
- **Live sync** (new scheduler, `FOOTBALL_LIVE_SYNC_INTERVAL_SECONDS`, default 60): only matches that are `LIVE`, or kick off within `FOOTBALL_LINEUP_WINDOW_MINUTES` (default 75), or finished without final facts. For those: refresh the fixture and call `getMatchFacts`. After a match is `FINISHED`, one last facts call sets `facts_final_at`; no calls after that.
- API-Football (paid): live matches × 1 call a minute; with our leagues that stays far under a 7 500/day plan (07 §2.3). football-data.org: the live sync does nothing useful (no facts), so it is off for that provider.

## 5. Storage (owned by `football`)

| Table / column | Content |
|---|---|
| `matches.venue`, `matches.live_minute`, `matches.facts_final_at` | from facts |
| `matches.head_to_head` (`jsonb`), `matches.head_to_head_fetched_at` | provider meetings as returned, newest first |
| `match_squad_players` + `position`, `grid_row`, `grid_column`, `rating numeric(3,1)` | lineups; rows upserted on every facts call (ratings change live) |
| `match_lineups(match_id, team_id, formation)` | one row per team |
| `match_events(id, match_id, team_id, sort_order, minute, extra_minute, type, player_name, related_player_name)` | replaced as a whole on every facts call (the provider list is the truth) |
| `match_team_stats(match_id, team_id, key, value)` | replaced as a whole |
| `competition_standings(competition_id, team_id, position, points, played_games, updated_at)` | replaced per competition per run |

Form is computed, not stored: the team's last 5 `FINISHED` matches before this kickoff, in any competition we hold, newest first, as `W`/`D`/`L` (penalty shoot-outs count as a draw).

## 6. Man of the Match prediction (ADR-0037)

- The pick is the existing `MOTM` pick type of the prediction (`{ type: 'MOTM', playerId }`), sent in the same `PUT /prediction` next to the required `EXACT_SCORE`. Leaving `MOTM` out keeps an earlier pick, so a score saved from a match card never loses it; there is no "clear my pick".
- **Opens** when the match has a stored lineup (both teams). Before that the API answers `409 MOTM_PICK_NOT_OPEN`; the screen shows "opens when the lineups are out".
- **Locks** at kickoff, with the same database-clock check as the score (CLAUDE.md §2.6). Any player of either lineup, starter or bench, is valid; anything else is `422 MOTM_PLAYER_NOT_IN_LINEUP`.
- **Winner**: when the final facts are stored, the player(s) with the highest provider rating. Ties are co-winners. No ratings at all → no result (`NO_RESULT`), and the pick scores nothing.
- **Points**: from the prediction rule set (`motmPick` points). The values are open (DEC-95) and scoring itself waits for P3.2: until then the pick is stored and the result shown, with no points.
- The community vote of P9 (PRD 5.3) is dropped; P9 is replaced by this.

## 7. API (`docs/api/API.md`)

- `MatchDetail` gains `venue`, `minute` (live only), `lineupsAvailable`.
- `GET /v1/matches/{id}/preview` → `{ headToHead: { meetings: Meeting[], homeWins, draws, awayWins } | null, form: { home: TeamForm, away: TeamForm } }`; `TeamForm = { results: ('W'|'D'|'L')[], standing: { position, points, competitionName } | null }`.
- `GET /v1/matches/{id}/timeline` → `{ events: MatchEvent[], stats: TeamStat[] }`, events newest first, side as `HOME`/`AWAY`.
- `GET /v1/matches/{id}/lineups` → `{ teams: [{ side, teamId, formation, starters: LineupPlayer[], bench: LineupPlayer[] }] }`; `LineupPlayer = { playerId, name, shirtNumber, position, grid: { row, column } | null, rating: number | null }`.
- `GET /v1/matches/{id}/motm` → `{ status: 'WAITING_FOR_LINEUPS' | 'OPEN' | 'LOCKED' | 'DECIDED' | 'NO_RESULT', leaders: LeaderRating[], winners: LeaderRating[] }`; `leaders` = top 3 by rating while live.
- All are read-only, `U` (signed in), and answer empty lists, never `404`, when the match exists but the data does not.

## 8. Build order

1. **D.4a** facts: port, mock adapter, API-Football adapter, storage, live sync. Tests: mapper units, sync integration (Testcontainers).
2. **D.4b** `timeline`, `lineups`, `MatchDetail` fields. e2e.
3. **D.4c** `preview`: head-to-head (mock, football-data.org, API-Football), standings, form. Unit + e2e.
4. **D.4d** MOTM pick: validation, lock, winner on final facts, `motm` endpoint. Unit + e2e with the DB clock.
5. **M2** the screen in four states from the canvas, goldens in Arabic and English.

Non-goals: odds, player photos, push "lineups are out" (the reminder button waits for P13b notifications and is not drawn until then), the P9 vote.
