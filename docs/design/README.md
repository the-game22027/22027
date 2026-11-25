# App design

The Figma file is the source of truth for screens: **[The Game — App Design](https://www.figma.com/design/6aji5F7anaL30JeSE1LvBS)** (Starter plan, 3 pages: 01 Foundations, 02 Components, 03 Screens; one Section per flow).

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
| Sign-in · New player | One screen for sign-in and sign-up: social sign-in only (ADR-0012) means both are the same tap, and the server creates the account the first time |
| Sign-in · Returning player | Same screen when the device remembers a past sign-in: "welcome back" copy and the last provider marked |
| Sign-in · Signing in / failed / iOS | The tapped provider spins and the others are disabled; a failure is a red-card banner; iOS adds Sign in with Apple first (DEC-48) |
| Player card · First time | Display name (prefilled from the provider), optional username, favourite team; the card previews live |

Prototype flows start at **1 · First launch (Android)**, **2 · Returning player** and **3 · First launch (iOS)**.

**Not a toggle:** the screen has no "log in / sign up" switch. With social sign-in only, the switch would change the words but not the action. The state comes from the device instead (new or returning), and a hint line covers a returning player on a new phone.

## Flow 2: shell and predictions · Flow 3: battle mode entry

Built by the plugin in `design/figma-plugin/` (see its README), because the Figma MCP tools on the Starter plan allow about 20 calls a month.

- **Nav:** 5 slots, right to left: الماتشات (opens first) · الترتيب · **الملعب** (center, not a tab) · الشلة · حسابي. Man of the Match voting lives on the match, settings under حسابي.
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

## Open

- The app name: `Brand / Wordmark` is a placeholder ("ذا جيم", from `appTitle`).
- Next flows: home, finding a match, the first game (BUZZER) with its animation spec, results.
- Sound and haptics for every moment: [sound-and-haptics.md](sound-and-haptics.md) (two product questions open there).
