# Games UX pass

Product owner, 2026-12-11. Branch `feat/m2-games-ux`. One pass per game: this first pass covers the screens every battle shares, البازر (Buzz), and the setup and lobby screens. The next pass takes the next game on the same branch.

The product owner gave these changes directly in the session instead of drawing them on the design canvas first, because most of them are motion and feel that can only be judged on a phone. **Canvas sync is a required step (§8):** once the product owner approves the result on a device, the affected artboards are redrawn so the canvas stays the source of truth (AGENTS.md §2).

Everything below still follows CLAUDE.md: the server decides (§2.6), no text outside the ARB files, tokens and core components only, files of 200 lines at most, golden tests in Arabic and English.

## 1. Screens every battle shares

### 1.1 The «نكمل» hold between rounds

**Bug: yellow double underlines under every line of the sheet.** `BattleHostScreen._withHold` (`arena/presentation/views/battle_host_screen.dart`) puts `BattleHoldBar` beside the game screen's `Scaffold` in a bare `Stack`. The bar is not inside the Scaffold, so its `Text` widgets have no `Material` ancestor and inherit Flutter's fallback `DefaultTextStyle`, the one that draws a yellow double underline ("consider putting your text in a Material"). Our styles set font, size and colour but no `decoration`, so the underline shows through. It also covers the end of the round result: the last lines of the list sit under the sheet.

**Fix:**
1. `BattleScaffold` gets a bottom slot for the hold: the host provides the hold through an inherited scope (`BattleHoldScope`), and `BattleScaffold` shows it under the body, inside its `Scaffold`. The body shrinks above it instead of being covered. `BattleScaffold`'s constructor stays backward compatible.
2. A game screen that does not use `BattleScaffold` keeps the overlay, wrapped in `Material(type: MaterialType.transparency)`, with the body given bottom padding equal to the strip's height.
3. Regression test: pump the hold over a game screen and assert that no `Text` in it resolves a style with a `decoration` (the fallback style), in Arabic and English.

**New look: one simple strip instead of a sheet** (`BattleHoldStrip`):
- A floating capsule, 64 high, 16 from the screen edges, above the bottom safe area, on `NightMatchColors.card` with a faint border. It slides up and fades in (200 ms) when the hold opens and goes away when the server starts the next round.
- **Start:** the players as small overlapping avatars (28), each with a green tick badge once ready (grey ring before). More than 4 players: the first 3, then «+N».
- **Middle:** one line: the commentator line (§1.3), or «الجولة {n} جاية» when there is none. Under it, after I tap: «مستنيين {name}…» (one left) or «مستنيين الباقيين…».
- **End:** the «نكمل» accent pill (at least 44 high) with the seconds left in a thin ring around it; red in the last 10 seconds. After I tap, it turns into a muted «جاهز» with a tick, and the ring keeps counting.
- Gone: the giant `00:58`, the wrapping chips and the footnote. The ring's semantics label says what the footnote said.
- Unchanged: `battle:continue`, `battle:hold` and the reducer.

### 1.2 The top bar: two sides that mirror each other

**Problem:** the two players are not mirror images (screenshot of 2026-12-11). The bot badge sits under the bot's score and lifts its digits; each score's distance from the centre depends on its side's content; Oswald digits are proportional, so `10` and `0` start at different places; and with one segment, the single segment dot reads as a minus sign: «0 - 10».

**Fix** (`engine/presentation/widgets/battle_bar*.dart`):
- One mirrored row of five zones: `[person 64][score 52][centre][score 52][person 64]`. Both scores sit in fixed boxes the same distance from the centre, centred, on the same baseline, the same size, with tabular figures (`FontFeature.tabularFigures()`).
- The bot badge moves to the bot's avatar (a small «بوت» tag over the bottom of the circle), so it never moves the score.
- The centre shows the segment dots only when the battle has 2 or more segments, spaced so they never read as a minus; with one segment, a thin faint vertical divider.
- When the server's score changes, the number counts up (300 ms) with a short pulse and glow in that side's colour. Reduced motion: no tween.
- The room bar (`RoomBar`) is not part of this pass.

### 1.3 The commentator (المعلّق)

Short Egyptian lines that react to how the match is going, shown in the hold strip (§1.1) after each round. They are presentation only: they read the scores and round results the server sent, and decide nothing.

**Which line** (a pure function, unit-tested, first rule that matches wins):

| Moment | Rule (1v1) |
|---|---|
| `comeback` | I lead now, and I was behind before this round |
| `lastRound` | the next round is the segment's last, and the gap is at most one round's worth |
| `losingBig` | behind by at least two rounds' worth |
| `losing` | behind by less |
| `level` | level, after at least one round |
| `winningBig` | ahead by at least two rounds' worth |
| `winning` | ahead by less |

- "One round's worth" is the median of the positive round points in this battle so far (its largest, before there are two); with none yet, any gap is small. Points scales differ by game, so a fixed number would be wrong.
- Rooms with 3 or more players: `winning` if I am first alone, `losing` if I am last alone, otherwise `level`; no "big" lines.
- The battle id picks where its turn through a group starts and each round moves one on, so a line does not change on rebuild and two rounds in a row never get the same one.
- **Tone:** cheeky, never insulting, no swearing, gender-neutral («الخصم», not «الراجل»). The English lines say the same thing in English football talk, not word for word. Copy: `battleBanter*` in the ARB files, 24 lines in 7 groups.

### 1.4 «لقينالك خصم!» (match found)

**Problem:** title, the two players, then a large empty pitch circle (a `Spacer`), then the games card at the bottom.

**New layout** (`arena/presentation/widgets/match_found_view.dart`, `face_off.dart`, `segments_card.dart`), top to bottom, with no `Spacer`. It scrolls on short phones:
1. **Header:** «لقينالك خصم!» and a chip under it: random match «ماتش رسمي · بيتحسب في الترتيب» (trophy icon), room «ماتش ودّي مع الشلة».
2. **Face-off band:** two player cards in a broadcast split. My half is in my colour and the rival's half in theirs, with a slanted seam and a VS badge on it. Each card has a big avatar (84), the name and, for a bot, the «بوت» tag. After I tap «جاهز», «إنت جاهز» with a tick appears under my card. The server does not send the rival's readiness, so nothing is shown for it. The cards slide in from their sides (300 ms).
3. **«برنامج الماتش»:** one row per segment: the game's mark (`GameArt` thumbnail or wordmark), name, one-line tagline and a rounds pill; the first row is tagged «أول فقرة». Under the rows: the match's total rounds.
4. **«جاهز»** with the time left, as today, then «مستني الباقي…».

Every value comes from `battle:found`: players, segments, config, `readyDeadlineAt`. Rank, form and head-to-head have no endpoint yet, so they are not shown (§9).

## 2. البازر (Buzz)

All in `lib/features/battles/games/reveal/`, plus the shared feedback widgets in `engine/presentation/widgets/feedback/` that the next games reuse. Haptics follow the vocabulary in `sound-and-haptics.md` (tap, thud, slam, yes, no). Every result moment fires on the server's event, never before.

### 2.1 The question flows in smoothly

**Problem:** `BuzzerQuestionCard` types each clue character by character (`characters.take(n)` every frame). Arabic letters change shape as the next one arrives, the last word grows and jumps to the next line, and the text stops and starts with each server clue. It reads as jerky, not as a flow.

**Fix: words fade in one after another on a layout that never moves.**
- The revealed text is laid out once. Each word is its own `TextSpan` in one `Text.rich`, so Arabic shaping and line breaks stay fixed while it animates. Only each word's opacity moves from 0 to 1, so nothing reflows.
- A new clue's words are spread evenly over about 70% of `revealIntervalMs`, 60 to 160 ms apart. Each fades in over about 260 ms (ease-out), so the text keeps flowing and has finished before the next clue arrives.
- The grey bars of the hidden steps stay after the text; the bar of the clue being revealed fades out as its words fade in.
- **When someone holds the buzz, the text completes instead of pausing.** The server counted the clue as revealed and scores the round on it, so the player answering must see all of it. Every word the server sent becomes visible within 150 ms. Today's "pause in place" hides text the server already gave.
- After a wrong answer, the flow goes on from where it was. Reduced motion: whole words, no fade. The typing cursor goes away.

### 2.2 Pressing the buzzer: you know it's you

- **Press (local, before the server answers):** the button squishes (scale 0.92, 90 ms), a ring ripples out from it, `tap` haptic, and it shows a waiting ring until the server answers. It never says "you got it" before the server does.
- **The server gives me the buzz** (`round:buzzed` with me): a shockwave ring from the buzzer across the studio (400 ms), the studio turns to the buzz colour (it already does), `slam` haptic. «الإجابة معاك!» pops in (scale 0.6 → 1.08 → 1, 350 ms) with the points a right answer is worth now under it. The answer bar slides up with the keyboard already open (§2.6).
- **The rival got there first** (`round:buzzed` with them, or the ack `BUZZ_TAKEN`): the button shakes once (250 ms) and greys out, «{name} سبقك!» shows, `no` haptic.

### 2.3 Wrong answer

- My wrong answer (`round:wrong` with me): the answer bar shakes; the notice card pops in with a red ✕ badge, which scales in with a small turn; the studio flashes red, as it already does; `no` haptic.
- In the result list, a wrong line shows the red ✕ badge before «قلت: …» and the answer muted with a strike-through.

### 2.4 Right answer

- I won the round (`round:result`): «صح!» bounces in (0.7 → 1.1 → 1); a green ✓ badge pops on the answer card; `+{points}` counts up from 0; one green ring of light pulses out from the card; `yes` haptic; the top bar's score counts up (§1.2).
- The rival's right answer gets the ✓ badge and the rival's colour on their line; no celebration for me.

### 2.5 The answer's crest

The answer card shows «ن ل» for «نادي ليفربول» because it draws the initials of the answer's name. The server will send the crest (§4), and the card shows it with `NetworkCrest`, which caches it, handles SVG and PNG, and falls back to the short code while loading or on error. A player's line in the result list shows the crest of the club they named too. A club with no logo shows the shield icon instead of initials.

### 2.6 to 2.9 Found in review (product owner's list extended)

- **2.6 The keyboard opens by itself when I hold the buzz.** Today the answer field needs a tap first, inside an answer window of a few seconds. `AnswerBar` gets `autofocus`, and the buzzer turns it on.
- **2.7 «ليه؟»:** the server already sends `explanation` with a BUZZER result, and the app drops it. Show it under the answer when present.
- **2.8 One-line round headline:** «البوت المبتدئ جابها» at 48 px wrapped to two lines (about 150 px). Use the rival's avatar plus «جابها!», with the name under it.
- **2.9 No jumps:** notices appear and disappear at once and push the buzzer down. Use `AnimatedSize` with a fade and slide switcher (200 ms).

## 3. Setup and lobby: walking into a match

### 3.1 League logos next to every competition

- **Files:** `apps/mobile/assets/leagues/<topic-slug>.svg` for every slug in `data/config/topics.toml` (15), plus `general.svg`. They are compiled by `vector_graphics_compiler` like the icons (pubspec `assets/leagues/`), keep their real colours, and are small: metadata stripped, about 12 KB each at most where the shape allows.
- **Source:** the logos' SVG files on Wikipedia and Wikimedia Commons, each with its URL and licence status in `assets/LICENSES.md`. Most are trademarks without a free licence: development only until checked (DEC-110). `national-teams` and `general` are drawn by us.
- **Display:** `LeagueLogo(slug:, size:)` in `lib/core/design/leagues/` maps the slug to its file. Inside the topic card's round mark (36) the logo sits on a light disc, so dark logos stay readable; picked adds the accent ring. An unknown slug, or a file that fails to load, shows today's ball icon.

### 3.2 The General logo

Drawn by us: a crest-shaped shield in the accent green with a white ball and three small stars above it: "all of football", the app's own competition. Flat, no text, readable at 20 px.

### 3.3 Level icons

Line icons drawn by us in `assets/icons/`, on a 24 grid with stroke 2 and round caps like the rest of `AppIcons`, one colour so `AppIcon` can tint them:

| Level | Icon | Caption |
|---|---|---|
| مختلط | a ball with two crossing shuffle arrows | «من كل حتة» |
| سهل | a training cone | «تسخين» |
| متوسط | a football boot | «ماتش رسمي» |
| صعب | a ball in flames | «ديربي نار» |

Both level pickers use the same tiles: the game setup's `GameSetupLevelTiles`, which today draws bars, and the room setup, which today uses a plain `SegmentedTabs`. Each tile has the icon above the name and the caption under it; picked is the accent; a level that cannot fill the rounds stays greyed, as today.

### 3.4 Matchday words and the room lobby

- Section titles: «البطولة» (was «التصنيف» / «المواضيع») and «مستوى الماتش» (was «المستوى»).
- The room lobby (`RoomLobby`): the code card becomes a **match ticket**, with «تذكرة الماتش», a perforated divider and the code on the stub. The players list becomes **«التشكيلة · {count} من {max}»**, each player with their seat number on a shirt badge and the host with a captain's armband («C»). The games summary becomes **«برنامج الماتش»**: game names, the picked topics as small league logos instead of a comma list, and the level's icon.

## 4. Crests in answers: data and contract (extends DEC-106)

- **Data** (`data/`): `catalog.jsonl` lines gain an optional `logoUrl` for `CLUB`, `NATIONAL_TEAM` and `COUNTRY` entities: the club's logo (P154), a national team's or country's flag (P41), or the override in `kb_overrides/team_logos.csv`, written as the Commons thumbnail URL like the LINEUP crests (07 §5.11). `kb logos:fetch` covers every catalog club and country, not only the teams of `core.match`. New bundle `dev-0027` (`main` took `dev-0026` for the H1 data fixes first).
- **Backend:** `answer_entities.logo_url` (nullable text, migration), written on import (upsert; a missing `logoUrl` clears it) and checked by the bundle parser (an `https` URL, at most 500 characters, only on those three kinds). Every `EntityRef` the engine sends gains `logoUrl` when the entity has one. Nothing is revealed early: a logo travels only with a name the server is already sending.
- **Contract** (`docs/api/WEBSOCKET.md`): `interface EntityRef { entityId: string; name: string; logoUrl?: string }`. Additive: older apps ignore it.
- **Mobile:** Buzz reads it first (§2.5); the other games pick it up in their own passes.

## 5. Who builds what

| # | Work | Agent (provider · model) | Folders it may change |
|---|---|---|---|
| 0 | This plan, contract and data docs, ARB copy, pubspec entry, integration, goldens, commits | Orchestrator (Claude Opus 5.5) | `docs/`, `apps/mobile/lib/l10n/*.arb`, `apps/mobile/pubspec.yaml` |
| 1 | §4 data: catalog `logoUrl`, `logos:fetch` scope, `dev-0027` | Claude `data` (Sonnet 5.5) | `data/` |
| 2 | §4 backend: `logo_url`, import, `EntityRef.logoUrl` | Claude `backend` (Sonnet 5.5) | `apps/backend/` |
| 3 | §2 Buzz, the shared feedback widgets, `AnswerBar` autofocus | Claude `mobile` (Opus 5.5) | `games/reveal/`, `engine/presentation/widgets/feedback/` (new), `engine/presentation/widgets/answer_bar.dart` |
| 4 | §1 hold strip, top bar, commentator, match found | Claude Opus 5.5 (was ChatGPT, see below) | `arena/`, `engine/presentation/widgets/battle_bar*.dart`, `battle_scaffold.dart`, `engine/presentation/commentator/` (new) |
| 5 | §3 logo widget, General logo, level icons, setup and lobby | Claude Opus 5.5 (was ChatGPT, see below) | `lobby/`, `lib/core/design/leagues/` (new), `assets/leagues/general.svg`, `assets/leagues/national-teams.svg`, `assets/icons/level-*.svg`, `app_icons.dart` |
| 6 | §3.1 league logo files: source, clean, compile check | OpenCode (DeepSeek V4.1 Flash) | `assets/leagues/` (the 14 competitions), `assets/LICENSES.md`, `tool/svg/league_logos.json` (new) |
| 7 | Learn cards for the concepts below | OpenCode (DeepSeek V4.1 Flash) | `learn/mobile/`, `learn/backend/` |
| 8 | Review of the whole diff against this plan | Claude `reviewer` (Opus) | read-only |

- **ChatGPT did not answer (2026-12-11):** both Codex tasks failed with "Connection failed: error sending request" (twice for #4), and a one-word test task got no reply in 45 s. The product owner moved #4 and #5 to Claude Opus.
- Folders are disjoint. Agents 4, 5 and 6 work in their own git worktrees and are merged back by the orchestrator. The others share the main checkout.
- **ARB files belong to the orchestrator.** All copy for this pass is written before the agents start (`battleHold*`, `battleBanter*`, `battleMatchFound*`, `battleBuzzer*`, `battleAnswer*`, `roomLevel*Hint`, `roomTicket*`, `roomLineup*`, `roomCaptain*`, `roomProgram*`). An agent that needs one more line adds it right after one of its own keys, in both files.
- **Goldens:** each agent updates only the goldens in its own test folders. A change to the shared top bar changes every game's goldens; the orchestrator regenerates and checks them once after the merge.
- **Order:** 1, 2, 3, 4, 5 and 6 run in parallel; then the merge and checks; then 7 and 8; then fixes.

## 6. Concepts to teach (learn cards, CLAUDE.md §7)

- `learn/mobile/`: why text without a `Material` ancestor gets yellow underlines (`DefaultTextStyle`); staggered word fades on a fixed layout (no reflow, Arabic shaping); tabular figures for scores; vector assets compiled at build time; optimistic press feedback versus server-confirmed results.
- `learn/backend/`: additive contract changes (a new optional field that old clients ignore).

## 7. Done when

1. Every item in §1 to §4 works on a phone against the dev backend, in Arabic and English, and with reduced motion on.
2. No text in a battle screen shows the fallback underline. The new regression test fails on the old code.
3. Golden tests for every new or changed state: the hold strip (waiting, I'm ready, last 10 s), the top bar (human, bot, two segments), match found (random, room), Buzz (reveal mid-flow, answering, too late, locked out, right, wrong with crest), setup tiles and logos, room lobby.
4. `dart format`, `fvm flutter analyze` and `fvm flutter test`, `npm run lint`, `typecheck`, `test`, `test:integration` and `depcheck:boundaries` in `apps/backend`, and `pytest` and `ruff` in `data/` all exit 0.
5. The reviewer's findings are fixed or answered.

## 8. After approval: canvas sync

Redraw on the canvas copy (`design/preview/project/`) and publish: `BattleBar`, the hold strip (new component artboard), `MatchFound`, `BuzzerReveal`, `BuzzerAnswering`, `BuzzerLockedOut`, `BuzzerResult`, `BuzzerRoundLost`, `GameSetupNext`, `RoomSetup`, `RoomLobby`, `RoomLobbyMember`.

## 9. Later, not in this pass

- Rank, form and head-to-head on «لقينالك خصم!» need a backend endpoint (the same gap as `FriendProfile`).
- Sounds (`sound-and-haptics.md` has two open product questions); this pass adds haptics only.
- The commentator during play, not only between rounds, if the product owner likes it.

---

# Pass 2: Grid (جريد), and how every game closes

Product owner, 2026-12-12, from a phone screenshot of Grid. Branch `feat/m2-games-ux-grid`. Same rules as pass 1: the server decides, copy in the ARB files, tokens and core components only, files of 200 lines at most, goldens in Arabic and English. The canvas sync of §8 grows by the artboards named below.

## 10. Every battle

### 10.1 Points fly onto the score (replaces the result sheets)

When `round:result` arrives with points for a player (`points[participantId] > 0`), a big «+14» pops in the middle of the screen in that player's colour (scale 0.6 → 1.1 → 1, 350 ms), holds 500 ms, then flies along a curve onto that player's score in the top bar (450 ms, shrinking) and fades. On landing, the bar's score counts up (pass 1, §1.2) with its pulse. The rival's points fly the same way, to the rival's side, 250 ms after mine.

- The number is the server's: `round:result.points` (or the score difference the event carries). The app adds nothing.
- Until a flight lands, the bar keeps showing the score before the round (`BattleScoreHoldback`, an inherited scope the bar reads), so the count starts when the number arrives.
- Reduced motion: no flight; the bar shows the new score at once.
- Shared: `engine/presentation/widgets/feedback/points_flight*.dart`, mounted once by the battle host, so every game gets it. Games stop drawing their own `+N` in result sheets.

### 10.2 The last round is never skipped

Today `battle:completed` replaces the game at once, so the last round's result is never seen. The host now keeps the game screen for the last round when the battle completes: the game shows its round result (its own closing state), the points fly, and a strip like «نكمل» says «صفارة النهاية» with «النتيجة» (the final whistle screen). It opens by itself after 4 seconds. One reusable host piece (`BattleFinalRoundCurtain`), with each game's own result state inside it: no game needs its own code for this.

### 10.3 The final whistle (`BattleEnd`) with spirit

- Staggered entrance: kicker, then the title pops (scale + fade), then the scoreboard slides up, then the buttons.
- Won: a burst of confetti in the two team colours from the top, a trophy glow behind the title, `yes` haptic. Lost: the title drops in with a small shake, muted world, `thud`. Draw: a calm pulse.
- The scores count up from 0 to the final score.
- Reduced motion: everything at rest at once.

### 10.4 Segment intro and room setup show the game's animation

- `SegmentIntroView`: the game's animated scene (`GameArt`) large above its name.
- Room setup: «الألعاب بالترتيب» rows show the game's `GameArt` thumbnail instead of the number circle (the order stays the row order), and «زوّد لعبة» cards show the thumbnail instead of the icon.

### 10.5 The top bar and the hold strip

- The scoreboard capsule is frosted glass: our `GlassEdge` gains a frosted mode (backdrop blur, translucent fill, the same lit corners).
- No world draws a dotted strip at the top any more (Grid's chalk line, Auction's ticker band).
- Commentator lines are short (about 20 characters), so the strip never cuts them with «…». A test lays out every line, Arabic and English, in the strip at 360 px and fails on an ellipsis.

## 11. Grid

### 11.1 Screens

- **No result sheet.** At the round's end the board stays: its three winning cells pop one after another in their owner's glow and the other cells fade back (product owner, 2026-12-12: a white line over the names broke the theme), a stamp «كسبت الجولة!» / «{rival} كسب» / «تعادل» pops over the board and settles, empty cells fade in their sample answers, and the points fly (§10.1). Reporting a cell becomes a small flag button above the board.
- **No world behind Grid** (product owner, 2026-12-12, after three tries: drifting lights crossed the board, a poster X and O was tiring, a wash of colour was still noise). The board sits on the plain night colour; the cells, the moments and the points carry the game.
- **Moments, as in Buzz:** my claim: the cell flips into my colour with the name popping in, a ✓ badge and `yes`; the rival's claim: the cell flips into theirs with `thud`; a wrong answer: the cell shakes with a ✕ badge and `no`; my turn starts: the selected cell pulses and the turn pill slides in. Reduced motion: no flips, pulses or shakes.
- **Criterion headers** show the crest (club), the flag (country) or a trophy (a competition or award) from `EntityRef.logoUrl`, with the name under it; the initials circle stays only as a fallback.
- **Wording:** the answer bar prompt reads as a sentence per pair of kinds: «من إيطاليا ولعب في برشلونة», «لعب في برشلونة وريال مدريد», «لعب في برشلونة وكسب كأس العالم». Timeouts name the player in the second person: «خلص وقتك», «عدّيت الدور».

### 11.2 More kinds of cells (data)

Today every board is 3 clubs × 3 nationalities. Boards now mix columns (rows stay clubs):

| Column | A player fits when | Data |
|---|---|---|
| `NATIONALITY` | as today | citizenship |
| `CLUB` | he also played for this club (never one of the row clubs) | spells |
| `COMPETITION_WON` World Cup | he was in a World Cup winning squad | Fjelstul squads |
| `COMPETITION_WON` Ballon d'Or | he won the Ballon d'Or | `kb_overrides/ballon_dor.csv` |

- No contract change: the kinds already exist in `round:start` (`GridCriterion`). The Ballon d'Or is an award, carried as `COMPETITION_WON` with its catalog entity (kind `COMPETITION`); the app says «كسب {name}» for both.
- Every cell keeps `minAnswers` valid players, and the difficulty still comes from the emptiest cell. A board has at most one honour column, so a cell never needs a Ballon d'Or winner who also won the World Cup.
- New bundle `dev-0028`; `08` §3.2 and `07` §5.8 are updated.

### 11.3 Not in this pass

- Nationality as an adjective («إيطالي»): the catalog has country names, not demonyms, and Arabic demonyms are not a rule. It needs a reviewed demonym list in the catalog (a data and contract change). The sentence «من إيطاليا» says the same thing meanwhile.
- Per-cell points during the round: the server adds them at the round's end (`points.perCell`), so they fly with the round's points.

---

# Pass 3: الخزنة (Vault)

Product owner, 2026-12-12: the same treatment as Buzz and Grid, keeping Vault's world as it is. Branch `feat/m2-games-ux-vault`. The shared pieces of pass 2 (points flying onto the score, the last round never skipped, the final whistle) already serve Vault.

## 12. Vault

### 12.1 Moments (every one on a server event; haptics from `sound-and-haptics.md`)

| Moment | Server event | What moves | Haptic |
|---|---|---|---|
| A key pressed | none (local typing) | the key squishes (0.92), the digit rolls up into the slot | tick |
| The slot I am typing in | none | a cursor blinks after the digits | none |
| A digit leaks | `vault:leak` | the slot turns yellow with the digit rolling in, its question's «= n» pops in, the toast pops in and fades after 3 s | tick |
| My code is wrong | ack of `vault:try` with `lockedUntil` | the code plate shakes and flashes red, the lockout panel pops in, its seconds pulse | no |
| The lockout ends | `lockedUntil` passes on the server clock | the keypad comes back | tap |
| The rival misses | `vault:tried` | their «جرّب n مرات» pill pops | none |
| The vault opens | `round:result` | the headline pops like a stamp, the code's digits roll in one after another, the questions fade in in turn; the points fly (§10.1) | yes if I opened it, no if the rival did |

Reduced motion keeps every state and drops the motion.

### 12.2 Anti-slop

- The result has no «+1 نقطة» line (the points fly) and no fake disabled «الخزنة الجاية بتفتح…» button (the «نكمل» strip opens the next round).
- The keypad is the only input, so it must feel like one: each key answers the finger.
