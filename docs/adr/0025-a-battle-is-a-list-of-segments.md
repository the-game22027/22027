# ADR-0025: A battle is a list of segments (فقرات)

- **Status:** Accepted
- **Date:** 2026-11-24
- **Related:** DEC-59 (decided here), DEC-87, DEC-41, DEC-65; ADR-0020; `08-battle-games.md` §19; supersedes the "one queue per game type" default of DEC-59

## Context
Until now a battle plays one game type: `roundCount` rounds of BUZZER, or of GRID, and so on. Matchmaking has one 1v1 queue per game type (DEC-59 default), and a room plays the one game its host picked.

The product owner set the two ways to play on 2026-11-24:
- **Random online match:** a match made of several segments, each a different game. The segments change from match to match: they are drawn from a pool we choose.
- **Room with friends** (1v1 or a group): the host picks the games and how many questions each one gets. Each game has an official question count in config, which is the default.
- Leaderboard points come from random matches only, never from rooms (DEC-41, already built: rooms earn 0).

13 queues would split a small player base 13 ways, and the bot fallback would hide it by turning most battles into bot battles. One mixed queue fills faster.

## Decision
- **Every battle is a list of segments.** A segment is `{ gameType, roundCount }`. Rounds run in order across segments; `roundNo` keeps counting across the whole battle, and each round carries its `segmentNo` and `gameType`. A one-game battle is a list of one segment.
- **Each segment snapshots its own game config** (`battles.config.segments[].game`), so a segment plays exactly like that game does today: its first mover (rock-paper-scissors at the start of a segment whose game uses it), its `targetScore` (ends the segment, not the battle), its bot.
- **Random matchmaking has one queue.** At match time the server draws `matchmaking.segments.count` segments from `matchmaking.segments.pool` with the battle's seeded random. The pool lists each game with the rounds it plays in a random match. Only games with a bot and played by 2 can be in the pool.
- **A room's host builds the segment list** in `LOBBY`: games in order, each with a question count (default = that game's `roundCount`, the official count; limits in config). The room's topics and level apply to every segment.
- **The match result comes from segment places, not raw points** (DEC-87). Raw points of different games are not comparable (a GRID line against a BUZZER answer), so each segment ranks the players and gives place points from config; the battle ranks by place points.

## Alternatives considered
| Option | Why not |
|---|---|
| Keep one queue per game type (DEC-59 default) | Splits the player base 13 ways; the owner chose a mixed match |
| One mixed queue, one random game per battle | Simpler engine, but not what the owner described: a match has several segments |
| Sum raw points across segments | Games with big scores (GRID, AUCTION) would decide every match |
| Fixed segment order for every random match | Rejected by the owner: the segments change |

## Consequences
- **Good:** one queue, so humans meet humans sooner; a match feels like a show with segments; rooms can build their own evening; every game built so far is reused unchanged inside a segment.
- **Bad:** the engine, the snapshot, play-state, the bot and the mobile state now handle a game change mid-battle; a match is longer, so its length needs watching (DEC-87); `battles.game_type` no longer describes a multi-game battle.
- **Revisit:** if random matches feel too long, or if players ask to pick one game in random play.
