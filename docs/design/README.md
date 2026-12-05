# App design

**The design canvas is the source of truth for screens** (product owner, 2026-11-27): <https://claude.ai/artifact/8FEMWMkapvsvYy44orw8HD>, copied into git in [design/preview/project/](../../design/preview/project/) so every agent can read it ([AGENTS.md](../../AGENTS.md)). The Figma file **[The Game — App Design](https://www.figma.com/design/6aji5F7anaL30JeSE1LvBS)** is an older copy of the first flows.

**Colours since 2026-12-03: Midnight** ([ADR-0035](../adr/0035-midnight-theme.md)): a navy night with a grass-green accent (`#4ADE80`) and an orange rival. The canvas still draws the night-match colours below; the app maps them (`apps/mobile/tool/svg/theme_colors.py`). Where this section says amber, read the accent.

## Direction v0.1: Night match (2026-11-24)

- **Arabic first, right-to-left.** Egyptian Arabic copy with matchday energy; English mirrors it later (ARB files).
- **UX before decoration.** One main action per screen (amber), every state designed: loading, error, empty, offline.
- **Football, not a generic app.** Every screen stands on a drawn pitch under floodlights; scoreboard amber is the only accent; errors are referee cards. No stock photos, stock Lottie, purple gradients or glassmorphism.
- **Tokens:** Figma variables `Color` (Night match mode) and `Space & radius`; text styles Lalezar (headlines), Readex Pro (UI, Arabic + Latin), Oswald (digits). Flutter's theme copies these names.
- **The server decides.** Screens show server states; an animation never reveals a result before the server sends it (CLAUDE.md §2.6).

## Flow 1: splash → sign-in → player card (prototype)

| Frame | What it shows |
|---|---|
| Splash · 1–3 | Lights off → floodlights on → wordmark and tagline (Smart Animate, ~2.5 s) |
| Sign-in · New player | One screen for sign-in and sign-up: Google, Facebook and X are the same tap for both (the server creates the account the first time), and a username + password button opens `PasswordSignIn` / `PasswordRegister` (ADR-0031). A first social sign-in goes on to `PlayerCardSetup`, where the username is required |
| Sign-in · Returning player | Same screen when the device remembers a past sign-in: "welcome back" copy and the last provider marked |
| Sign-in · Signing in / failed / iOS | The tapped provider spins and the others are disabled; a failure is a red-card banner; `PasswordSignIn` and `PasswordRegister` draw their server answers as `state` (wrong, locked, busy, taken, reserved); no Sign in with Apple (DEC-48) |
| Player card · First time | Display name (prefilled from the provider), optional username, favourite team; the card previews live |

Prototype flows start at **1 · First launch (Android)**, **2 · Returning player** and **3 · First launch (iOS)**.

**Not a toggle:** the screen has no "log in / sign up" switch. With social sign-in only, the switch would change the words but not the action. The state comes from the device instead (new or returning), and a hint line covers a returning player on a new phone.

## Flow 2: shell and predictions · Flow 3: battle mode entry

Built by the plugin in `design/figma-plugin/` (see its README), because the Figma MCP tools on the Starter plan allow about 20 calls a month.

- **Nav:** 5 slots, right to left: الماتشات (opens first) · الترتيب · **العب** (center, not a tab; renamed from الملعب by the product owner, 2026-11-27: an action, not a place) · الشلة · حسابي. Man of the Match voting lives on the match, settings under حسابي.
- **Battle mode is its own app:** the center button walks out of the tunnel (lights off → on) into a full-screen arena with no nav bar; leaving asks only when it costs something (searching, or a running battle).
- **Matches tab:** date strip (time runs right to left), competition chips, match cards in every state: open, predicted, live, finished, postponed, cancelled. A prediction is `+ / −` per team and **saves itself** (product owner, 2026-11-24); the server locks it at kickoff.
- **Match details:** scoreboard, my pick and points with "ليه؟", friends' picks (after kickoff, DEC-21), Man of the Match vote with its one-hour countdown.
- **Numbers:** Western digits everywhere (scores, times, timers) so the Oswald digits and the copy match; a score in a sentence names the winner ("أتلتيكو يكسب 2-0") so the reading direction never flips it.
- **Placeholders:** points values (DEC-01 is open), team crests (codes until real data, R1).

## Flows 4–6: battles (البازر, إكس أو, and the screens every game shares)

Built by the plugin's **Build battle games** command; an interactive preview of the same screens lives in the design canvas.

- **Every battle screen has the same skeleton:** the top bar (me on the right in amber, the opponent on the left in blue, the game and round in the middle) and, for typed answers, the answer bar at the bottom. Players learn it once.
- **Every game has its own world** (product owner, 2026-11-25: UX first, make people want to play every day), drawn from its metaphor: البازر is a TV quiz studio, إكس أو a coach's chalk tactics board; the shared match screens stay on the pitch at night.
- **The world reacts to the game:** the studio turns amber when I buzz, red after a wrong answer, green after a right one. Feedback lands before the text is read.
- **Readability first:** a world is faint during a timed turn and full strength on intro and result screens; everything read or tapped sits on a solid card.
- **Me amber, opponent blue** (`player/rival`): they differ in lightness too, so colour-blind players tell them apart.
- **Wrong answers are red cards** (`Banner / Red card`) that say what happened and what it means for the turn.
- **البازر:** the revealed part of the question is one text block (Arabic wraps right to left); hidden pieces are bars under it; the points for answering now count down live (10 + 2 per hidden piece).
- **الخزنة (preview only, not in the plugin yet):** a steel vault door that turns red while I am locked out and opens in gold light; the 4 code slots and their 4 questions are tied by number and by highlight; a phone-style digit keypad (left to right, like every phone); leaked digits are yellow and marked اتكشف for both players.
- **إكس أو:** rock-paper-scissors decides who starts; the board is the hero; after the round, empty cells show one right answer each.

## Worlds in Flutter (2026-11-27)

The game worlds of the preview (`design/preview/project/`: Pitch, Studio, Vault, …) become Flutter widgets on one shared engine, so a new game's world is one small file.

- **Drawn in code, no images or Rive.** Every world is a dark base plus 4–6 simple layers (radial glow, floodlight beams, rings, LED dot grid, lamps, chalk lines). A `CustomPainter` draws them from the same numbers as the preview's `looks` tables, so any agent can edit a world as text, and the app ships no image for it.
- **A look per state.** Each world has a small immutable look class (`StudioLook.forMode(StudioMode.buzz)`, `PitchLook.forLights(...)`); `GameWorld` animates between two looks (colour and strength, about 0.45 s) when the state changes.
- **Still between states** (product owner, 2026-11-27: battery and readability). Nothing moves on its own; a world changes only when the game state changes. Ambient motion may come later on intro and result screens only.
- **Presence:** `WorldPresence.full` on intro and result screens, `faint` during a timed turn, where the whole world fades behind the solid cards.
- **Design space 390 × 844:** x and sizes scale with the screen width, y with its height, so a world fills any phone the way the artboard fills the preview.
- **Cheap to draw:** the world sits under a `RepaintBoundary` and repaints only while it animates; the reduced-motion setting makes changes instant.
- **Where:** the engine and the shared Pitch world in `lib/core/design/worlds/`; a game's world in its battle module (`games/<game>/presentation/widgets/`). Golden tests keep every state of every world as a picture.

## Building screens in Flutter (2026-11-27)

ADR-0030 and `docs/design/screens-plan.md`: tokens in `lib/core/design/` (`NightMatchColors`, `MatchSpacing`, `MatchRadius`, `MatchSizes`, `context.matchText`), one widget per component artboard in `lib/core/design/components/`, the four tabs in one shell with the center العب button opening `/play`. A test refuses raw colours and fonts outside `lib/core/design/`. Fonts are bundled.

## Game logos (DEC-101)

Each game has a face: a backdrop drawn from its world, an English wordmark in a typeface of its own, and its Arabic name underneath. In code: `GameStage`, `GameWordmark`, `GameBackdrop` and `findGameBrand` in `lib/core/design/games/`; the fonts are Latin-capital subsets in `assets/fonts/wordmarks/`. Use these widgets wherever a game is shown as a card or a title. The source is the "أسامي الألعاب" sheet; the `PlayHome` and `Squad` artboards on the canvas still draw the older cards.

## Open

- The app name: `Brand / Wordmark` is a placeholder ("ذا جيم", from `appTitle`).
- Next flows: home, finding a match, the first game (BUZZER) with its animation spec, results.
- Sound and haptics for every moment: [sound-and-haptics.md](sound-and-haptics.md) (two product questions open there).
