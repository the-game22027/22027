# Screens plan: three agents, no conflicts

Product owner, 2026-11-27. The app's screens are built in Flutter (`apps/mobile`) from the design canvas, by three agents working at the same time. This file says who builds what, in which order, and the rules that keep their branches from conflicting. Read [AGENTS.md](../../AGENTS.md) and [CLAUDE.md](../../CLAUDE.md) first.

## 1. The agents

| Agent | Role |
|---|---|
| **Orchestrator** (the main Claude Code session) | Owns every shared file, builds the foundation (phase 0) and the battles feature, reviews every PR, keeps the design copy in sync, and asks the product owner before each merge |
| **Carbon** (a second Claude Code session) | Matches, predictions, ranking, splash and onboarding |
| **Neon** | الشلة (friends), حسابي (account), settings and sign-in |

Each agent works in **its own git worktree on its own branch**. Two sessions never share a folder:

```bash
git worktree add ../the-game-<track> -b feat/m2-<track> main
```

## 2. Phases

| Phase | Who | What | Gate to the next phase |
|---|---|---|---|
| **0. Foundation** | Orchestrator | Theme tokens and fonts, shared components, the app shell, a routes file per feature, an ARB block per track (§4) | Its PR is merged into `main`; the others then run `git merge main` |
| **0'. Clean architecture** (in parallel with phase 0) | Carbon, Neon | Finish M1.6 (ADR-0028) in their own features: domain, data and view models only, **no screens** | Each agent's M1.6 PR is merged |
| **1. Screens** | All three | Each builds the screens of its track (§3), one flow per PR | Every artboard of the track is built |
| **2. Games** | All three | The game screens, one game per PR, on the shared `BattleScaffold` (§3.4) | Starts when `BattleScaffold`, `BattleBar` and `AnswerBar` are merged |

## 3. Who owns what

An agent edits only the folders in its own row. Artboard names are the files in [design/preview/project/](../../design/preview/project/); search [canvas.json](../../design/preview/project/canvas.json) for their titles.

### 3.1 Orchestrator: branch `feat/m2-foundation`, then `feat/m2-arena`

- **Folders:** `lib/core/`, `lib/app/`, `lib/features/battles/` (engine, lobby, shared battle widgets), `pubspec.yaml`, `l10n.yaml`, `test/helpers/`, `test/architecture/` rules, `openapi/` and `packages/api_client/`, `design/`, `docs/`, `CLAUDE.md`, `AGENTS.md`, `.claude/`.
- **Phase 0:**
  - the Night match tokens (colours, spacing, radii, sizes as constants; type as the `MatchTypography` theme extension) and the bundled fonts (Lalezar, Readex Pro, Oswald), ADR-0030;
  - shared components with the artboards' names (`lib/core/design/components/`): `AccentButton`, `SecondaryButton`, `DangerButton`, `SolidCard`, `Pill`, `PlayerAvatar`, `ScreenHeader`, `MatchNavBar` (`Nav`), `SegmentedTabs`, `MatchSwitch`, `CodeCells` (`JoinCode`), and the shared states of `OfflineStates`: `OfflineBanner`, `LoadingCards`, `ErrorCard`, plus `EmptyState`;
  - the shell: five tabs, the center العب button opening the arena full screen;
  - a routes file per feature (`lib/features/<feature>/<feature>_routes.dart`: `home`, `leaderboards`, `splash`, `onboarding` for Carbon; `social`, `account`, `settings`, `server_status` for Neon; `battles`), so no agent edits the router. Tab roots: `/home`, `/ranking`, `/squad`, `/me`; the arena `/play`. Unbuilt tabs show `ScreenComingSoon` until their screen replaces it;
  - the ARB blocks of §4 and a test that fails on a colour or a spacing number written outside `lib/core/design/`.
- **Phase 1 artboards:** `PlayHome`, `PlayGameSheet`, `ArenaSearching`, `ArenaLeave`, `MatchFound`, `SegmentIntro`, `BattleEnd`, `BattleBar`, `AnswerBar`, `RoomBar`, `RoomSetup`, `RoomLobby`, `RoomLobbyMember`, `RoomInviteSheet`, `JoinCode` (room), `RoomLinkFailed`, `Invite` (the banner), and the first game, البازر (`BuzzerReveal`, `BuzzerAnswering`, `BuzzerRivalWrong`, `BuzzerResult`).

### 3.2 Carbon: branch `feat/m2-matches`

- **Folders:** `lib/features/football/`, `predictions/`, `leaderboards/`, `home/`, `splash/`, and a new `onboarding/`, with their `test/features/<feature>/` folders.
- **Phase 0' (M1.6):** `predictions`, `leaderboards`, `home`, `splash`.
- **Phase 1 artboards:** `Main` (the matches tab), `NoMatches`, `MatchCard`, `Details` (with the Man of the Match vote), `Leaderboard`, `Splash`, `OnboardBattle`, `OnboardPredict`, `OnboardLeague`.

### 3.3 Neon: branch `feat/m2-squad`

- **Folders:** `lib/features/social/`, `account/`, `settings/`, `server_status/`, with their `test/features/<feature>/` folders.
- **Phase 0' (M1.6):** `social`, `settings`, `server_status`.
- **Phase 1 artboards:** `SignIn`, `PlayerCardSetup`, `Squad` (the friends tab), `FriendSearch`, `FriendRequests`, `FriendProfile`, `Account`, `Settings`.
- **Not yet, the backend is missing:** the leagues tab and every `League*` artboard (P9); the online section of `Squad` (P8e online status); the head-to-head score in `FriendProfile` and the stats in `Account` (no endpoint yet). Build the rest of each screen, and list what is missing under "Needs from others" in the PR. Never fake it.

### 3.4 Phase 2: the games (split confirmed when phase 2 starts)

Each game lives in its own `lib/features/battles/games/<game>/` folder, so games never conflict with each other.

| Orchestrator | Carbon | Neon |
|---|---|---|
| `WHO_IS_PLAYER`, `IMPOSTER` | `GRID`, `HEX`, `BRIDGE`, `LINEUP`, `HIGH_PRESS` | `VAULT`, `MINES`, `AUCTION`, `ONE_TWO`, `THREAD` |

The battle engine, `BattleScaffold`, the bars and the game registry stay the orchestrator's. A game that needs a change there asks for it under "Needs from others".

**How a game is built in phase 2:**
1. Replace your game's placeholder `lib/features/battles/games/<game>/presentation/views/<game>_screen.dart` (it receives the live `BattleState`). `games/game_screens.dart` already points at it: never edit that list.
2. Build it on `BattleScaffold` (`engine/presentation/widgets/`): your game's world, `BattleBarOfState(battle: …)`, your round in the middle on solid cards, and `AnswerBar` for typed answers (its timer follows the server clock).
3. Send commands through the battle session's round commands (`sendRoundCommand`); show only what the server sent.
4. Your game's world goes in `games/<game>/presentation/widgets/` on the world engine (`lib/core/design/worlds/`), like `StudioWorld`.
5. The host screen (`arena/presentation/views/battle_host_screen.dart`) shows the segment intro before your first round and your screen after it; rock-paper-scissors (the first mover) is the orchestrator's.

## 4. Rules that prevent conflicts

1. **Shared files belong to the orchestrator.** Need a component that another track will use too? Build it inside your feature (`presentation/widgets/`) and write "promote to core" in the PR; the orchestrator moves it.
2. **Routes:** add routes only in your feature's `<feature>_routes.dart`. Never edit `lib/app/router.dart`.
3. **Text (ARB):** every key starts with your track's prefix and goes inside your block of `app_en.arb` and `app_ar.arb`, keys sorted:
   - Orchestrator: `play…`, `room…`, `battle…`, plus `common…` (shared words, orchestrator only);
   - Carbon: `matches…`, `predictions…`, `ranking…`, `onboarding…`, `splash…`;
   - Neon: `squad…`, `friends…`, `account…`, `settings…`, `signIn…`.

   A merge conflict in an ARB file is resolved by keeping both lines.
4. **Architecture allowlists** (`test/architecture/*_allowlist.dart`): M1.6 removes the lines of your own features only. A conflict there is resolved by removing both lines.
5. **Generated code:** only the orchestrator regenerates the REST client. Each agent regenerates its own freezed files (`build_runner`) and commits them.
6. **Staying current:** update your branch with `git merge main` (never rebase), after every merge into `main`.
7. **No backend or contract changes** from Carbon or Neon. Missing endpoints and fields go under "Needs from others".

## 5. A screen PR is done when

1. It builds the artboards it names (in the PR title), with every state they show, from the canvas copy.
2. It uses the theme tokens and core components. It has no raw colours, no hard-coded text, nothing over 200 lines.
3. It has golden tests for each state, in Arabic (right to left) and English, and its PR shows the goldens next to the artboard.
4. `dart format`, `fvm flutter analyze` and `fvm flutter test` all exit 0.
5. The orchestrator reviewed it and the product owner approved the merge.

## 6. Agents never

- commit to `main`, merge their own PR, or push to another agent's branch;
- edit `design/preview/` or publish to the canvas;
- build a screen or state that has no artboard (design it on the canvas first);
- commit prompts (`docs/prompts/` stays local).
