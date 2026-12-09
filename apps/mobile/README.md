# apps/mobile

Flutter app for the football prediction & trivia game (A-09; ADR-0011, ADR-0014). Android and iOS.

Decided in ADR-0014:
- Flutter latest stable, pinned with `fvm` (committed `.fvmrc`);
- Riverpod for state and dependency injection, go_router for navigation;
- application id deferred (DEC-52): placeholder `com.example.thegame`, `.dev` suffix for the dev flavor.

## Setup

```bash
dart pub global activate fvm           # once per machine
cd apps/mobile
fvm install                            # installs the version in .fvmrc
fvm flutter pub get                    # also generates lib/l10n/generated
```

## Run against the dev backend

By default, `config/dev.json` points to the hosted Azure dev server (`https://api.158-158-49-110.sslip.io`), so no local Docker or `adb reverse` is needed:

```bash
fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
```

To run against a **local** backend (`npm run start:api:dev`, port 3000) instead, use `config/local.json`:

```bash
# Android emulator or USB device: make the phone's localhost:3000 reach this machine's port 3000
adb reverse tcp:3000 tcp:3000
fvm flutter run --flavor dev --dart-define-from-file=config/local.json
```

Without `adb reverse`, an Android emulator reaches the host at `10.0.2.2`: copy `config/local.json` to an untracked file with `"apiBaseUrl": "http://10.0.2.2:3000"` and pass that file instead. Cleartext HTTP is allowed only in the dev flavor (`android/app/src/dev/AndroidManifest.xml`).

Check the connection on the **Server status** screen (icon in the app bar): it calls `GET /health/ready`. Then, on the sign-in screen, open **Dev sign-in** and use any subject (for example `alice`). **Continue with Google** needs the setup below.

## Flavors and config

| Flavor | Android id | App label | Config | Sign-in |
|---|---|---|---|---|
| `dev` | `com.example.thegame.dev` | The Game (dev) | `config/dev.json` (Azure dev HTTPS) or `config/local.json` (`http://localhost:3000`) | Google, plus dev sign-in (`POST /v1/_dev/auth/sign-in`) |
| `prod` | `com.example.thegame` | The Game | `config/prod.json` (placeholder URL) | Google |

- Config is passed with `--dart-define-from-file`; `AppConfig` validates it at startup and stops the app if a value is missing. Config files hold only URLs, flags and public client ids, never secrets.
- `googleServerClientId` is empty in the committed files, so the Google button is disabled. Put your web client id in a local, uncommitted copy of the config file (see below).
- `--flavor` (Android) and the `flavor` value in the define file must match; `main.dart` checks it.
- iOS: no separate schemes yet (they cannot be verified without macOS). Run iOS with only `--dart-define-from-file=config/<flavor>.json`; the bundle id is `com.example.thegame` for both.

## Google sign-in setup

Free, about 20 minutes, done once by the project owner in [Google Cloud Console](https://console.cloud.google.com/). No Firebase.

1. Create a project, then **APIs & Services → OAuth consent screen**: user type External, publishing status **Testing**, and add your Google accounts as test users.
2. **Credentials → Create credentials → OAuth client ID → Web application**. Its client id (`…apps.googleusercontent.com`) is the `googleServerClientId`: Google puts it in the ID token's `aud`.
3. **Create credentials → OAuth client ID → Android**, once per flavor: package `com.example.thegame.dev` and `com.example.thegame`, with the SHA-1 of the signing key. For debug builds:
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA1
   ```
   The app never sends this client id; Google matches it by package name and SHA-1. If Google Cloud refuses the `com.example.*` placeholder, the application id (DEC-52) has to be decided first.
4. App: copy `config/dev.json` to `config/dev.local.json` (git-ignored), set `"googleServerClientId"` to the **web** client id, and run with `--dart-define-from-file=config/dev.local.json`.
5. Backend (in the backend worktree's `.env`, not here): `GOOGLE_CLIENT_IDS` must contain the same web client id, or the backend answers `401 PROVIDER_TOKEN_INVALID`.
6. The emulator needs a Google account: use a system image **with Google Play** and sign in on the device.

## Code layout

Clean architecture in every feature (ADR-0028). Battles, football and account are moved; the other features still have the old `data/`, `application/`, `presentation/` folders (ROADMAP M1.6).

```
lib/
├── main.dart              # reads config, sets up ProviderScope overrides
├── app/                   # root widget, router (with the session guard), theme
├── core/                  # shared: config, network, errors, json, models, session, storage, time, l10n, routing, widgets
├── features/<feature>/
│   ├── domain/            # plain Dart: models (freezed), repository interfaces, use cases when needed
│   ├── data/              # services (generated API or socket), mappers (DTO → domain), repository implementations
│   ├── presentation/      # view_models (Riverpod Notifier, one immutable state), views, widgets
│   └── <feature>_providers.dart   # composition root: the service and repository providers (a view model's provider sits next to it)
├── features/battles/
│   ├── battles_providers.dart     # composition root: socket, repositories, snapshot reader, device clock
│   ├── engine/            # game-agnostic: events and ports, BattleState and its reducer, parsers, socket, clock, session view model
│   ├── lobby/             # how a battle is created: matchmaking, rooms, play-state
│   └── games/
│       ├── game_registry.dart     # GameType → GameModule; the only file that knows every game
│       └── <game>/{domain,data,presentation}/   # events, round, reducer · parser, snapshot reader, module · actions
└── l10n/                  # app_en.arb, app_ar.arb (+ generated/, not committed)
packages/api_client/       # generated REST client (never edit by hand)
openapi/openapi.json       # snapshot of the backend contract
```

**Fixed folders** (`test/architecture/folder_rules_test.dart`): a feature holds only `domain/`, `data/`, `presentation/` and its `<feature>_providers.dart`, and every Dart file sits in one of its layer's folders:
- `domain/`: `models`, `repositories`, `use_cases`, and for battles `events`, `reducers`, `ports`;
- `data/`: `services`, `mappers`, `repositories`, and for battles `parsers`;
- `presentation/`: `view_models`, `views`, `widgets`, and for battles `actions`.

In battles, every module (`engine/`, `lobby/`, `games/shared/`, `games/<game>/`) has the same three layers; `games/shared/` holds pieces several games use, and any game may import it.

**Adding a game** (the contract is in ADR-0028 "As built"; `learn/mobile/game-modules-and-a-registry.md` explains it): its events extend `GameRoundEvent` and apply themselves through the game's pure reducer; `data/parsers/` has its parser, snapshot reader and `GameModule`; `presentation/actions/` has its commands on the `RoundCommandSender` port plus an extension on `BattleSessionViewModel`. Outside the folder only two lines change: the `GameType` code in `core/models/game_type.dart` and the module in `game_registry.dart`. Tests go in `test/features/battles/games/<game>/`, and the live moves in `test_live/moves/`.

**Rules** (`test/architecture/import_rules_test.dart`):
- `presentation → domain ← data`. Domain imports only Dart, `freezed_annotation`, its own feature's domain and `core/models`, `core/errors`, `core/json` (the typed JSON reader, plain Dart): never Flutter, Riverpod, dio, `api_client` or socket code. Presentation never imports `data/`; data never imports `presentation/`.
- A feature never imports another feature; shared things move to `core/`. Only `app/` (the router) knows every feature.
- A game never imports another game; `engine/` reaches a game only through the registry, and events are routed by `gameType`, never by which keys a payload has.
- Only `data/` and `core/network/` import `package:api_client`.

**Generated models:** domain models, round states and view-model states use `freezed`. After changing one, run `fvm dart run build_runner build --delete-conflicting-outputs --force-jit`; the generated `*.freezed.dart` and `*.g.dart` files are committed (like `packages/api_client`) and never edited by hand.

**File length:** no Dart file is longer than 200 lines; aim for about 100. Generated code (`packages/api_client`, `lib/l10n/generated`, `*.g.dart`, `*.freezed.dart`) is exempt. `test/architecture/file_length_test.dart` fails on any file over the limit, in `lib/`, `test/` and `test_live/`.

## How it talks to the backend

| Channel | Source of truth | In the app |
|---|---|---|
| REST | `docs/api/API.md` → backend OpenAPI (`/docs-json`), snapshotted in `openapi/openapi.json` | Generated Dart client in `packages/api_client`; regenerate on contract change, never edit by hand |
| WebSocket (`/battles`) | `docs/api/WEBSOCKET.md` | Hand-written Dart message types + `socket_io_client` (M3) |

Every request carries `Accept-Language` (app language), a fresh `X-Request-Id`, and, on routes the contract marks as secured, `Authorization: Bearer <accessToken>`. A `401` on a secured route triggers **one** token refresh (`POST /v1/auth/refresh`, rotation); requests that failed with an older token retry with the new one instead of refreshing again. Only a refused refresh (`400`/`401`/`403`) signs the player out; no network, `429` or `5xx` keeps the session (ADR-0017). Errors are parsed from problem+json and shown by their `code` (`describeErrorForUser`).

Rules that matter for the client: the server is authoritative for every timer and score. Use `serverTime` for countdowns, never decide correctness or lock state locally, and show bots as bots (DEC-40).

## Updating the REST client

```bash
tool/update_openapi.sh          # needs the backend running; rewrites openapi/openapi.json
tool/generate_api_client.sh     # needs Docker; regenerates packages/api_client
```

Commit the snapshot and the generated code together. Running the generator twice gives no diff.

## Checks

```bash
dart format lib test            # generated code is excluded
fvm flutter analyze
fvm flutter test
fvm flutter build apk --flavor dev --debug --dart-define-from-file=config/dev.json
```
