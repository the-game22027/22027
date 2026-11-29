# ADR-0028: Mobile clean architecture: layers in every feature, one module per game

- **Status:** Accepted (product owner, 2026-11-26: "موافق + freezed")
- **Date:** 2026-11-26
- **Related:** ADR-0014 (mobile foundation), ADR-0019 (data layer before screens), ADR-0025 (segments); `apps/mobile/README.md` "Code layout"; `WEBSOCKET.md` §2, §4; the `flutter-apply-architecture-best-practices` skill

## Context
A review of `apps/mobile` on 2026-11-26 against Flutter's recommended architecture (UI layer with views and view models, data layer with services and repositories, optional domain layer) found layers in name only:

1. **No domain layer.** Models live in `data/` (`football_models.dart`, `prediction_models.dart`, `social_models.dart`, `battle_events.dart`), so presentation depends on data.
2. **No view models.** Screens call repositories themselves (`profile_screen.dart` saves the profile from widget state; `sessions_screen.dart`, `server_status_screen.dart`).
3. **No repository abstractions.** Repositories are concrete classes with their Riverpod provider inside the data file. A view model cannot be tested with a fake repository, only through a fake HTTP adapter.
4. **No services or mappers.** A repository calls the generated API and converts its DTOs in the same class.
5. **Battles are inverted and piled up.** Three files hold 55% of the app's 11,600 lines: `battle_events.dart` (2,954 lines: 13 games' events, all parsing and a generic JSON reader), `battle_state.dart` (2,225: 13 round classes, one reducer) and `battle_session_controller.dart` (712: session, matchmaking, rooms, play-state and every game's commands). Games are told apart by guessing payload keys (`containsKey('pots')`), although the server sends `gameType` in `round:start` and in `battle:snapshot`.
6. **The README's own rule is broken 15 times.** "A feature never imports another feature": `battles` and `rooms` import each other, and four features reach into `social/data`. Nothing enforces the rule.
7. **17 Dart files are over 200 lines.** CLAUDE.md §5 now sets 200 as the limit.

What is sound and stays: `AppError` with problem+json codes, the `BattleSocketConnection`, `TokenStorage` and `GoogleIdentityGateway` interfaces, the pure battle reducer and snapshot reader, the generated REST client in `packages/api_client` (ADR-0014), and l10n.

No battle screens exist yet (UI waits for Figma), so the structure can change now without breaking widgets. The stack is fixed (Flutter, Riverpod, go_router, the generated `dart-dio` client), the server stays authoritative (CLAUDE.md §2.6), and no paid tool is added.

## Decision
1. **Three layers in every feature, feature first.** The skill groups data and domain by type for the whole app; we group by feature, with the layers inside each one, because the 13 games must be separate modules.
   ```
   features/<feature>/
     domain/        models/ · repositories/ (abstract interfaces) · use_cases/ (only for complex or reused logic)
     data/          services/ · mappers/ · repositories/ (implementations)
     presentation/  view_models/ · views/ · widgets/
     <feature>_providers.dart     # composition root: service → repository
   ```
2. **The dependency rule:** `presentation → domain ← data`. Domain is plain Dart: it never imports Flutter, Riverpod, dio, `package:api_client`, `socket_io_client`, `data/` or `presentation/`. Presentation never imports `data/`. Data never imports `presentation/`. This is the backend's rule (CLAUDE.md §3) on the phone.
3. **The skill's pieces on our stack:**
   - a **view model** is a Riverpod `Notifier` or `AsyncNotifier` exposing one immutable state and command methods (the skill's `ChangeNotifier` is not our state library);
   - **dependency injection** is Riverpod providers. The service and repository providers sit only in `<feature>_providers.dart`, the feature's composition root; a repository provider is typed as the domain interface, so tests override it with a fake. A view model's own provider sits next to the view model, which would otherwise import the composition root while the root imports it;
   - a **service** wraps one generated API class or the socket and returns DTOs; a **mapper** is a pure function from DTO to domain model; a **repository** combines them and turns failures into `AppError`.
4. **`freezed` for immutable models** (domain models, round states, view-model states, event unions): it writes `copyWith`, `==` and `hashCode`, which are about a third of today's battle state code. `*.freezed.dart` and `*.g.dart` are generated and exempt from the line limit.
5. **Battles:**
   - `engine/` is the game-agnostic core: the event envelope, `seq` and resync, the `BattleState` shell, battle-level events, the socket service, the server clock, and the session view model with one `sendRoundCommand`.
   - `lobby/` is how a battle is created: matchmaking, rooms (the `rooms` feature moves in, which removes the cycle) and play-state.
   - `games/<game>/` holds one game, with the same three layers. **Domain:** its events, its round state, its reducer (pure) and its commands interface. **Data:** its JSON event parser, its snapshot reader, and its commands over the engine's command sender. **Presentation:** its view model and views when screens come. BUZZER and WHO_IS_PLAYER (and the switched-off CAREER) share `games/reveal/`.
   - `games/game_registry.dart` maps `GameType` to its `GameModule` and is the only file that knows every game. Routing is by `gameType` and event type, never by payload keys. An unknown game type keeps today's behaviour (no round).
6. **Shared models move to `core/`:**
   - `core/json/`: the JSON reader;
   - `core/models/`: `GameType`, `EntityRef`, the public user;
   - `core/errors/app_error.dart` becomes plain Dart, and its dio mapping moves to `core/network/`.
7. **Three tests enforce the rules** (the folder test added 2026-11-27, product owner) (plain Dart, no new dependency, run with `flutter test` in CI):
   - `test/architecture/import_rules_test.dart`: rules 2 and 5, no feature imports another, no game imports another, `engine/` reaches a game only through the registry, and only `data/` and `core/network/` import `package:api_client`;
   - `test/architecture/file_length_test.dart`: no Dart file over 200 lines in `lib/`, `test/` or `test_live/`;
   - `test/architecture/folder_rules_test.dart`: a feature (and each battle module) holds only its three layers and its `<feature>_providers.dart`, and each layer only its own folders (listed in `apps/mobile/README.md`).

   Each test keeps an allowlist of today's violators that may only shrink. CI stays green during the move, and no new file can break a rule.
8. **Tests mirror the layers:** domain and mappers get unit tests, repositories are tested through the existing fake HTTP adapter, and view models with fake repositories.
9. **Folders, not Dart packages.** A game is a few hundred lines; folders plus the import test isolate it without 13 pubspecs.
10. **The move is a pure refactor:** no contract or behaviour change. Every commit keeps `flutter analyze` and `flutter test` green (and `test_live` at the end of each PR). Files move with `git mv`.

## As built: battles (2026-11-26, ROADMAP M1.6 steps 3 and 4)
Where this differs from decision 5, this section wins.

1. **The engine contract** (`engine/domain/`):
   - `BattleServerEvent` is the base of every event.
   - A game's events extend `GameRoundEvent` and implement `applyTo(round, RoundContext)` through the game's own pure reducer, so the engine reducer handles only battle-level events, `seq` and the round-start shell. `RoundContext` gives a game you, the participants and the active (not forfeited) ones.
   - A `round:start` implements `GameRoundStarted`; `GameRoundStartedWithFirstMover` also names who moves first, and the engine keeps it on the battle.
2. **`GameModule`** (`engine/data/parsers/game_module.dart`) is `gameType`, `eventNames`, `parseRoundStart`, `parseEvent` and `readSnapshotRound`. `round:start` and the snapshot round are routed by `gameType`, other events by name, and an unknown game's `round:start` becomes an `UnknownBattleEvent`. The 3 reveal games are 3 modules over one parser. `game_registry_test.dart` stands in for exhaustiveness: one module per known `GameType`, one parser per event name.
3. **Ports** (`engine/domain/ports/`):
   - `BattleSocketConnection`, implemented by the Socket.IO service in `engine/data/services/`;
   - `RoundCommandSender`, implemented by the view model and used by every game's actions;
   - `ReadBattleSnapshot`, provided by `battleSnapshotReaderProvider`, so the view model never imports `data/`. The room readers it needs moved to `lobby/domain/`.
   - `battles_providers.dart` is the composition root for all three battle modules.
4. **The view model:** `BattleSessionViewModel` is a `Notifier` composed of mixins, each in its own file: command sending, clock sync, lobby commands, battle lifecycle.
5. **Commands sit in presentation, not data.** A game's commands are `<Game>Actions` in `games/<game>/presentation/actions/`, built on the `RoundCommandSender` port. An extension on the view model, in the game's folder, adds them (`session.highPress.stack(id)`), so the engine imports no game.
6. **freezed:** new round states and models use it (HIGH_PRESS). A freezed round `implements CurrentRound`, so the 11 older hand-written rounds did not have to change in the same step; converting them is a follow-up.
7. **Tests mirror the modules:**
   - `test/features/battles/{engine,lobby,games/<game>}/`, with fixtures and a session harness in `support/`;
   - `test_live/moves/<game>_moves.dart`, one `LiveGameMoves` per game, with `moves/live_moves.dart` as the test-side registry;
   - two barrel files export every battles type for tests only (`test/features/battles/support/battle_types.dart`, `test_live/support/game_types.dart`); `lib/` files import only what they use.
8. **Deviation from decision 10:** HIGH_PRESS (N10) joined in step 4 as a new game module, with the OpenAPI snapshot and client regenerated from the backend contract of PR #110. It is new behaviour, not a moved one. Everything else in the battles move is a pure refactor.

## Alternatives considered
| Option | Why not |
|---|---|
| The skill's layout by type (`lib/data`, `lib/domain`, `lib/ui/features`) | One game would be spread over three top-level folders; the owner wants each game as its own module |
| `ChangeNotifier` view models with `provider` or `get_it` | Riverpod is the fixed state library (CLAUDE.md §2.1); a `Notifier` is the same idea |
| No domain layer, models stay in `data/` | Presentation keeps depending on data and on DTO shapes, and view models cannot be tested without HTTP |
| Hand-written `copyWith` and `==` | About a third of the battle state code, and the 200-line limit could not be met without it |
| One Dart package per game | Compiler-enforced, but 13 pubspecs and build setups for a few hundred lines each; revisit if a game must ship or be tested alone |
| Keep `sealed class CurrentRound` with a `part` file per game | Exhaustive `switch`, but `part` files share one library's privacy, so games could reach into each other |

## Consequences
- **Positive:**
  - every layer can be tested alone, view models with fake repositories;
  - a screen can never call the network itself;
  - adding a game is one folder and one registry line;
  - wrong-game parsing is impossible;
  - the rules are enforced by tests, not by memory;
  - every file can be reviewed in one sitting.
- **Negative:**
  - more files and imports, and a code generation step (`dart run build_runner build`);
  - `CurrentRound` stops being sealed across games, so a `switch` over rounds is not exhaustive. A registry test checks that every known `GameType` has a module;
  - a large diff of moved code;
  - about five days of work.
- **Revisit:** if a game module passes about 1,500 lines in total, if games must be released or tested apart (packages), or if Riverpod's code generation becomes the norm for our providers.
