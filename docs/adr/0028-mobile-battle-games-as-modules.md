# ADR-0028: Mobile battles: one module per game behind a registry

- **Status:** Proposed
- **Date:** 2026-11-26
- **Related:** ADR-0014 (mobile foundation), ADR-0019 (data layer before screens), ADR-0023 (shared game pieces), ADR-0025 (segments); `apps/mobile/README.md` "Code layout"; `WEBSOCKET.md` §2, §4

## Context
The mobile battle code grew one game at a time inside three files: `battle_events.dart` (3,164 lines: 13 games' events, all parsing, and a generic JSON reader), `battle_state.dart` (2,466 lines: 13 round classes, one reducer, one snapshot reader per game) and `battle_session_controller.dart` (732 lines: commands for every game). Together they are 55% of the app's 11,600 lines. Their tests have the same shape: three files of 500 to 1,700 lines.

Measured on 2026-11-26:
- **Games are told apart by guessing keys.** `round:start` and the snapshot check `containsKey('pots')`, then `'isImposter'`, then `'roomCount'`, and so on. A new game whose payload shares a key with an older one is parsed as the wrong game. The server already sends `gameType` in `round:start` and in `battle:snapshot` (`live-battle.ts` `snapshotFor`: the current segment's game).
- **The README's import rule is broken 15 times.** "A feature imports `core/` and `packages/api_client`, never another feature": `battles` and `rooms` import each other (a cycle), and `predictions`, `leaderboards`, `rooms` and `battles` import `social/data` for the public user model. Nothing checks the rule.
- **Shared building blocks live inside battles.** `GameType`, `EntityRef` and `JsonObjectReader` sit in `battle_events.dart`, so anything that needs a game type imports the whole battle event file.

Adding a game means editing every one of those files. No battle screens exist yet (UI waits for Figma, M2+), so the structure can change now without breaking any widget. Constraints: the stack is fixed (Flutter, Riverpod, go_router, the generated `dart-dio` client), the server stays authoritative (CLAUDE.md §2.6), and no new paid tool.

## Decision
1. **Each game is a folder module** under `lib/features/battles/games/<game>/`:
   - `<game>_events.dart`: its server events and their parser;
   - `<game>_round.dart`: its round state, its reducer and its snapshot reader;
   - `<game>_commands.dart`: its commands (`controller.highPress.stack(cardId)`);
   - `<game>_module.dart`: its `GameModule`;
   - its tests in `test/features/battles/games/<game>/`.

   BUZZER and WHO_IS_PLAYER (and the switched-off CAREER) share one `reveal/` module, because they share one round shape.
2. **A `GameModule` interface and a registry.** A module declares its `GameType`, the event types it owns (`press:turn`, …), how it parses its `round:start`, how it applies its events to its round, and how it reads its snapshot. `games/game_registry.dart` maps `GameType` to its module; it is the only file that knows every game.
3. **Dispatch by `gameType`, never by guessing keys.** `round:start` is routed by `data.gameType`, a game event by its type, and the snapshot's `currentRound` by the snapshot's `gameType`. An unknown game type keeps today's behaviour (`GameType.unknown`, no round).
4. **`engine/` holds the game-agnostic battle core:** the event envelope, `seq` and resync, the `BattleState` shell (phase, players, scores, segments, rock-paper-scissors, finished rounds), the battle-level events, the socket connection, the server clock, and the controller core with one `sendRoundCommand`. The engine knows `GameRound`, never a concrete game.
5. **`lobby/` holds how a battle is created:** matchmaking, rooms (the `rooms` feature moves here, since a room exists only to start a battle) and play-state. This removes the `battles` ↔ `rooms` cycle.
6. **Shared models move to `core/`:** `core/json/` (the JSON reader), and `core/models/` (`GameType`, `EntityRef`, the public user model now in `social/data`).
7. **An import-rule test enforces the boundaries** (`test/architecture/import_rules_test.dart`, plain Dart, no new dependency, in CI with the other tests). Rules:
   - a feature never imports another feature;
   - a game never imports another game;
   - `engine/` never imports `games/` except `game_registry.dart`;
   - only `data/` imports `package:api_client`.
8. **Folders, not Dart packages.** A game is about 400 lines in a few files; folders plus the import test give the same isolation without 13 pubspecs.
9. **No Dart file is longer than 200 lines; aim for about 100** (product owner, 2026-11-26). It covers `lib/`, `test/` and `test_live/`; generated code is exempt. A game's module splits further when it needs to (for example `high_press_events.dart` and `high_press_event_parser.dart`), and its tests split by behaviour. `test/architecture/file_length_test.dart` fails on any file over the limit.
10. **The move is a pure refactor.** Behaviour, the WebSocket contract and the generated client are unchanged. Every step keeps `flutter analyze`, `flutter test` and `test_live` green. Files move with `git mv` so their history follows them.

## Alternatives considered
| Option | Why not |
|---|---|
| Keep three files, split later | Every new game (HIGH_PRESS was the 13th) makes the move bigger, and the key-guessing gets riskier with each payload. With no screens yet, the move is as cheap now as it will ever be |
| One Dart package per game (`packages/game_<x>`, pub workspace) | Enforced by the compiler, but 13 pubspecs, versions and build setups for about 400 lines each. The import test gives the same boundary. Revisit if a game must ship or be tested on its own |
| Keep `sealed class CurrentRound` with one `part` file per game | Keeps exhaustive `switch` over rounds, but `part` files share one library and its privacy, so a game can reach into another's internals: the coupling we are removing |
| A per-layer split (`events/`, `rounds/`, `commands/` folders, one file per game in each) | Smaller files, but adding or reading a game still means opening three folders; a game is one unit and should live in one place |

## Consequences
- **Positive:**
  - adding a game is one new folder and one registry line;
  - a game's events, state, commands and tests sit together;
  - wrong-game parsing is impossible;
  - the README's rule is enforced instead of hoped for;
  - every file is at most 200 lines, so a file can be read and reviewed in one sitting;
  - the screens (M2+) get one obvious place per game.
- **Negative:**
  - `CurrentRound` stops being sealed across games, so a `switch` over rounds is no longer exhaustive. A registry test checks that every known `GameType` has a module, and screens pick their widget through the module instead of a `switch`;
  - a large diff of moved code (mitigated: `git mv`, one game per commit, no logic changes in the same commit);
  - about three days of work.
- **Negative (file limit):** more, smaller files and more imports; a reader follows a game across several files of its one folder.
- **Revisit:** if a game module passes about 1,500 lines in total, if games need to be released or tested apart (then packages), or if the registry needs runtime loading (it should not: games ship with the app).
