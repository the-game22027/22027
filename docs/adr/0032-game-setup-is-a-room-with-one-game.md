# ADR-0032: Game setup is a private room with one game already chosen

- **Status:** Accepted
- **Date:** 2026-11-29
- **Related:** ADR-0020 and DEC-64 (topics and levels), ADR-0025 (segments), DEC-31, DEC-59; `08-battle-games.md` §8 and §19; `docs/design/README.md`

## Context
The product owner wants a screen that opens when a player taps a game's card in العب: how many rounds, which category (for games that have categories), which level, and a button that creates the match with friends (artboard `GameSetup`).

Rooms already do all of this. `PATCH /v1/battle-rooms/{id}` takes `segments` (`{ gameType, roundCount? }[]`), `topics` (up to `rooms.maxTopics`) and `difficultyLevel` (`MIXED`, `EASY`, `MEDIUM`, `HARD`, ranges in `rooms.difficultyLevels`); `GET /v1/battle-topics?gameType=` lists the topics with counts per level; a start that cannot fill the rounds fails with `409 NOT_ENOUGH_CONTENT`; a room earns no leaderboard points (DEC-41).

## Decision
1. **No new server contract.** Game setup is a screen over the existing room calls: it creates a room (`POST /v1/battle-rooms {gameType}`), then sets one segment, the topics and the level (`PATCH`), then opens the room's lobby, where the host invites friends and starts. Nothing the owner described needs a new endpoint, event or table.
2. **The artboard follows the rules that exist, not new ones:**
   - **Rounds:** from 1 to `maxRoundsMultiplier` × the game's official count (config, DEC-31); the default is the official count.
   - **Level:** `MIXED` (default), `EASY`, `MEDIUM`, `HARD`, each with its question count from `GET /v1/battle-topics`; a level that cannot fill the chosen rounds is disabled.
   - **Category = topics:** shown only for games that have topics for the caller's locale; one or several up to `rooms.maxTopics`, "General" when none.
3. **Where the numbers come from:** the app keeps the limits in `room_limits.dart` today (a mirror of the config, `TODO(DEC-59)`). A config endpoint can replace it later without changing this screen.
4. **Random matches stay as they are** (ADR-0025, DEC-65): no setup, no filters.

## Alternatives considered
| Option | Why not |
|---|---|
| A new "custom match" mode and endpoint | Rooms already are custom matches; a second concept would double the rules and the tests |
| Five levels (the first sketch) | The questions' `difficulty` is 1–5, but DEC-64 groups it into three levels on purpose, so a level always has enough questions |
| A fixed 1–5 rounds | A game's official count differs (1 to 5); the cap is already `maxRoundsMultiplier` × official |

## Consequences
- **Good:** no backend work and no contract change; setup reuses a tested path (room create, PATCH, topics, start); the first version can ship with the lobby the app already has.
- **Bad:** two round trips before the lobby (create, then patch); a failed patch leaves an empty room, which the screen closes (`DELETE /v1/battle-rooms/{id}` or the idle timeout).
- **Revisit:** if a config endpoint appears, or if players want a "quick custom match" without a lobby.
