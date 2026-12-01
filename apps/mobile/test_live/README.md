# Live check: the data layer against the real backend

`test/` checks the data and application layers against fakes. This folder runs the same
code against a **locally running backend**, with no screen (ROADMAP M1.5): REST through the
repositories, and one battle against the bot per game type through `BattleSessionViewModel`
and the state reducer. Every test signs in fresh dev users, so runs never depend on each other.

## Run it

```bash
# apps/backend: the API on :3000, with the dev question bundles imported and published
npm run start:api:dev

# apps/mobile
fvm flutter test test_live
```

- Not part of `fvm flutter test` (which reads `test/` only) and not run in CI: every file is
  tagged `live` and needs the backend.
- The URL comes from `config/dev.json` (`apiBaseUrl`); set `LIVE_API_BASE_URL` to use another.
- Without a backend, each file stops in `setUpAll` with one message saying how to start it.
- Battles need published content per game type (`questions:import` and `questions:publish`,
  CLAUDE.md §6). Without it the server answers `NO_CONTENT` and the test says so.

## What it covers

| File | Checks |
|---|---|
| `rest_checks_live_test.dart` | profile, sessions, football, a prediction, friends (accept, decline, cancel), blocks, user directory, leaderboards, play-state |
| `account_live_test.dart` | signing another device out and logging out (each session's refresh token is then refused), a refused access token refreshed and retried by the auth interceptor with reuse detection, account deletion |
| `reveal_battles_live_test.dart` | a full `BUZZER` and `WHO_IS_PLAYER` battle (`CAREER` is off, DEC-88); after `BUZZER`, reporting one of its questions (twice: a no-op) and a question never served (`QUESTION_NOT_FOUND`) |
| `grid_battle_live_test.dart` | a full `GRID` battle with rock-paper-scissors; a socket dropped during rock-paper-scissors |
| `reconnect_and_resume_live_test.dart` | a socket dropped mid-round (`battle:resync`); a second device resuming through `GET /v1/me/play-state` |
| `room_lobby_live_test.dart` | two phones whose socket the app's foreground provider opens: an invite arrives as an event, the host hears the guest join, leave and join again without a refresh, the start reaches both; a host who closes the room sends the guest out (`HOST_CLOSED`) |
| `mines_battle_live_test.dart` | a full `MINES` battle (burying, the detector's private answer, turns); a socket dropped during burying. Reported as skipped when the server answers `NO_CONTENT` |
| `auction_battle_live_test.dart` | a full `AUCTION` battle (pick a list, an all-in, raise, call, proofs and steals, first to `targetScore`); a socket dropped during bidding. Reported as skipped when the server answers `NO_CONTENT` |
| `vault_battle_live_test.dart` | a full `VAULT` battle (no first mover, wrong tries, a try refused `LOCKED_OUT`, leaks, the code revealed); a socket dropped after a wrong try. Reported as skipped when the server answers `NO_CONTENT` |
| `hex_battle_live_test.dart` | a full `HEX` board (rock-paper-scissors for the first pick, picks, races with a lockout, one clear when the bot owns a cell, `CONNECTED` or `MAX_PICKS`); a socket dropped during a race. Reported as skipped when the server answers `NO_CONTENT` |
| `high_press_battle_live_test.dart` | a full `HIGH_PRESS` battle (rock-paper-scissors for the first turn, dealt cards stacked, a claim once per battle and «أثبت!» challenges, the prover's one name). Needs bundle `dev-0016`; reported as skipped when the server answers `NO_CONTENT` |
| `radar_battle_live_test.dart` | a full `RADAR` battle (hide one of three dealt players, hunt with typed names, your readings in full, the bot's as colours only, the scout once, the reveal of every round); a socket dropped mid-hunt (`battle:resync` keeps the readings, the hunt clock and the card you hid). Needs bundle `dev-0017`; reported as skipped when the server answers `NO_CONTENT` |
| `exclusive_room_live_test.dart` | a private room of three test accounts, one device each (rooms have no bots): 3 rounds so each player is captain once, a refused pick by a non-captain, secret entries, a clash, a wrong name, a «قريتك» that hits and burns an exclusive, a socket dropped while writing then resynced, everyone's own entries only, placements. Needs bundle `dev-0017` and the REST client with `EXCLUSIVE`; it reads the bundle from disk to know real names (`support/exclusive_answer_key.dart`) |

The account checks use a revoked session's refresh token: access tokens stay valid until they
expire (15 minutes, `docs/architecture/04-auth.md`), so the next request would still pass.

Each battle fails when an event cannot be parsed (the message names the event, the field and
the payload), when `seq` has a gap in a normal run, or when the battle does not end
`COMPLETED` with placements (every round of `roundCount`, or until someone reaches
`targetScore` when the config has one). Afterwards, `play-state` must show no queue ticket and no battle.

The moves come from the battle state only, never from knowing the answers: buzz and type a
guess, claim a free cell or skip, bury guessed names (the server buries the rest at the
deadline), use the detector once, pick an auction list, open all-in once then bid low, raise
once and call, type guesses in a proof or a steal, try a vault code (one blind try, one while
locked out, then the last unknown digit once the leaks leave one), pick the first open hex cell (or clear
one of the bot's once) and type a famous name with the cell's letter, pick rock-paper-scissors. Rule values (`roundCount`, timers)
come from `battle:found.config`.

Each game's moves live in `moves/<game>_moves.dart` (a `LiveGameMoves`: `play` reacts to its
round, `record` counts the events its test checks); `moves/live_moves.dart` is the only file
that knows every game, so `live_battle.dart` (the run: socket, joining, a drop on purpose,
teardown) knows none. The shared waits, the end-of-battle checks and the log lines are in
`support/`.
