# Battle games: shared engine, game rules, answer catalog

How the game types of ADR-0015 run on one battle engine. Read with `03-workflows.md` §3-4 (matchmaking, rooms, engine lifecycle), `api/WEBSOCKET.md` (messages), `02-database.md` §4.6 and §4.8 (tables), and `07-football-data-and-questions.md` (where content comes from).

Every number in this file is configuration (per game type), never a constant. Names in `code` font are config keys.

## 1. Game types and mechanics

| Game type (`gameType`) | Mechanic | What is revealed step by step | The answer | Players |
|---|---|---|---|---|
| `BUZZER` | Reveal and buzz | The words of a question | An entity from the answer catalog, or a number | 2..N |
| `CAREER` | Reveal and buzz | A player's clubs, oldest first, with years if `showYears`. **Switched off (DEC-88):** not in the random pool or rooms; the code stays | A player | 2..N |
| `WHO_IS_PLAYER` | Reveal and buzz | Clues about one player (nationality, position, birth year, a club, a trophy...), hardest first. **Switched off (DEC-98):** not in the random pool or rooms; the code stays | A player | 2..N |
| `GRID` | Turns on a board | Nothing: the whole 3×3 board of criteria is shown | A player who fits a cell's row and column | exactly 2 (DEC-61) |
| `IMPOSTER` (المندس) | Clue turns and a vote (P8b, §18) | A footballer's name to all but the imposter; each player's clues | The imposter, by vote; a caught imposter guesses the name | 4..`maxPlayers`, rooms only |
| `MINES` (لغم) | Turns with hearts, hidden mines (N1) | A category; each player first buries mines in secret | Players of the category, no repeats | 2 |
| `AUCTION` (المزاد) | Bidding, then proof (N2) | A list title and its answer count | As many names of the list as you bid | 2 |
| `VAULT` (الخزنة) | Simultaneous race (N3) | Four questions with numeric answers (single or multi-digit); leaks on a timer | All 4 slot answers together, all or nothing | 2; 2..`maxPlayers` in rooms (§18.1) |
| `HEX` (الهجمة) | Hex board race (N4) | A board of letters; a question per picked cell | A name starting with the cell's letter | 2 |
| `LINEUP` (التشكيلة) | Simultaneous slot filling (N5) | A famous match's formation, 3 shown names (one fake) | The starting XI; accuse the fake | 2 |
| `TIME_MACHINE` (آلة الزمن) | Turns with hearts, years going back (N6) | A tournament edition per turn | One fact about that edition | 2 |
| `THREAD` (الخيط) | Simultaneous chained race (N7) | Five rooms, each question pointing at the previous answer | Each room's single answer | 2; 2..`maxPlayers` in rooms (§18.1) |
| `ONE_TWO` (وان تو) | Turn-based rally on a link graph (N8) | A seed name, then each answer as the next ball | A name linked to the ball by the pass type the opponent picked | 2 |
| `BRIDGE` (الكوبري) | Dots and boxes on a board of clubs (N9) | Nothing: the whole board is shown | A player who scored against both clubs of the picked line | 2 |
| `HIGH_PRESS` (الضغط العالي) | Stacked constraints with a pot, challenge or claim (N10, §20; backend and mobile data layer built, screens next) | A base card, then each card a player adds | One player who fits every card on the stack | 2 |
| `RADAR` (الرادار) | Hide and hunt at the same time, readings computed from player facts (N12, §22; designed) | Each player's dealt cards; a six-tile reading per guess | The player the opponent hid | 2 |
| `EXCLUSIVE` (انفرادة) | Secret entries, scored only when nobody else in the room wrote them (N13, §23; designed) | A list title and its answer count | Names of the list nobody else wrote; «قريتك» reads a friend | 3..`maxPlayers`, rooms only |
| `WHO_HOLDS` (مين معاه؟) | Open-ended card table with timed tile flips and live guessing (N14, §24; ADR-0038) | Each card's chosen shown condition, then one face-down tile every `flipMs` | The famous player behind a rival's card | 3..`maxPlayers`, rooms only, plays alone |
| `FORGED` (مضروبة) | Forge one name on a real match card, check the card forged for you, both at once (N15, §26) | A real match card: score, goals, lineups, captains, bench | The forged name and the truth, or "clean" | 2 |
| `SIEGE` (الحصار) | Turn-based 5×5 club board; every turn closes one cell until a player is trapped (N16, §25) | Nothing: the whole 5×5 board of clubs and question kinds is shown | A player who fits the chosen adjacent cell's club + kind, no repeats per battle | exactly 2 |

The new game types (DEC-68, plus `ONE_TWO` chosen on 2026-11-20) are designed one by one in track N; §9 holds what they share. A battle has **one** game type, chosen when it is created: by the queue the player joined (DEC-59), or by the host in a room. A battle is `roundCount` rounds of that game (DEC-31, per game type).

## 2. Engine and game rules

### 2.1 Who does what

| Part | Layer | Knows about |
|---|---|---|
| **Battle engine** | application (`battles`) | Participants, readiness, the round loop, timers, `seq`, persistence, reconnection, forfeits, bots, completion. It runs **one battle at a time per battle**: commands and timer firings for a battle are processed one after another, in arrival order, so two buzzes can never both "win" |
| **Game rules** | domain (`battles/domain/games/`) | One mechanic: what a round's state is, which commands are legal now, what a timer firing does, how the round ends and what it is worth. Plain TypeScript: no NestJS, no sockets, no database, time passed in |
| **Bot strategy** | domain, one per mechanic | When a bot buzzes and whether it is right (reveal and buzz); which cell it takes and whether it is right (grid) |

### 2.2 The game rules interface

The rules never perform side effects. They receive the round state and an input, and return the new state plus a list of **effects** that the engine carries out. This is the "functional core, imperative shell" pattern: the rules are pure and fully unit-testable with a fake clock, and all I/O lives in one place.

```ts
// battles/domain/games/game-rules.ts (shape, not final code)
interface GameRules<RoundState> {
  startRound(round: RoundSetup, now: Date): RulesStep<RoundState>;
  handleCommand(state: RoundState, from: ParticipantId, command: PlayerCommand, now: Date): RulesStep<RoundState> | Rejection;
  handleTimer(state: RoundState, timer: TimerKey, now: Date): RulesStep<RoundState>;
  participantLeft(state: RoundState, who: ParticipantId, now: Date): RulesStep<RoundState>;   // forfeit mid-round
}
interface RulesStep<S> { state: S; effects: Effect[] }
type Effect =
  | { type: 'EMIT'; to: 'ALL' | ParticipantId; event: BattleEvent }      // engine adds seq + serverTime
  | { type: 'SCHEDULE'; timer: TimerKey; at: Date }
  | { type: 'CANCEL'; timer: TimerKey }
  | { type: 'RECORD_ACTION'; action: RoundAction }                       // persisted to battle_round_actions
  | { type: 'END_ROUND'; result: RoundResult };                          // winner(s), points per participant
interface Rejection { code: string }                                     // becomes the ack's error code
```

- The registry maps `gameType → { rules, botStrategy, configSchema }`. `BUZZER`, `CAREER` and `WHO_IS_PLAYER` share `RevealAndBuzzRules`; `GRID` uses `GridRules`.
- Adding a game = a new rules class (or a new content kind for an existing mechanic), its bot strategy, its config schema, its content shape (§4) and its protocol events. The engine does not change.
- Rule: if the engine needs an `if (gameType === ...)`, the abstraction is wrong. Fix the interface instead.

### 2.3 What stays in the engine (all games)

Readiness and `WAITING_READY`; the first-mover phase `PICKING_FIRST` (rock-paper-scissors, §9.1); round sequencing and `roundCount`; timers (one scheduler per battle, keyed by `TimerKey`; all cancelled at battle end); `seq` and `serverTime` on every event; persistence of rounds and actions; disconnect grace and forfeit; `battle:resync` snapshots (built from the rules' state through a `snapshotFor(participant)` method, so a client only ever sees what was revealed); bot scheduling (bots send commands through the same `handleCommand` path, with no `clientMsgId`); scoring hand-off (`BattleScorer` totals the rounds' points; placements as before); completion and `BattleCompleted`.

### 2.4 Round runners (P6.4)

The engine (`LiveBattle`) owns the battle; one **round runner** per mechanic owns a round. `RevealRoundRunner` serves `BUZZER`, `CAREER` and `WHO_IS_PLAYER`; `GridRoundRunner` serves `GRID`. A runner wraps its pure rules, renders its events per viewer, drives its bot and builds its part of the snapshot. It calls back into the battle to emit, schedule timers, record actions and end the round. Picking the runner from the content's game type is the registry of §2.2; nothing else in the engine looks at the game type.

### 2.5 Nobody is rushed into the next round: «نكمل» (ADR-0042, DEC-107)

Product owner, 2026-12-08: like PES between halves, no round and no segment starts before every player says they are ready.

- After a `round:result` that does not end the segment, and after a `segment:end` that does not end the battle, the engine **holds**. It sends `battle:hold { nextRoundNo, deadlineAt, readyParticipantIds }` to everyone.
- Each player sends `battle:continue` («نكمل»). Every one is acknowledged and the engine sends `battle:hold` again with the new `readyParticipantIds`, so each player sees who is ready.
- The next round (or segment) starts as soon as every player still in the battle is ready, but never before the old pause (`betweenRoundsMs` plus the round's reveal hold, `betweenSegmentsMs` between segments), so a reveal is never cut. At `deadlineAt` (`engine.continueTimeoutMs`, 60 s in development) it starts anyway: one player cannot keep the other waiting.
- Bots are ready at once. A player who left is not waited for; a disconnected player is, until the deadline.
- `battle:resync` returns the hold in its snapshot (`hold`), so a returning player sees it.
- With `engine.continueTimeoutMs` absent the engine keeps the old fixed pause (tests and tools).
- The battle's first round keeps its own `battle:ready` (`WAITING_READY`) and, where configured, rock-paper-scissors.

## 3. Mechanics

### 3.1 Reveal and buzz (`BUZZER`, `CAREER`, `WHO_IS_PLAYER`)

Product rules: DEC-54 (decided structure), DEC-60 (wrong answers visible), DEC-33 (points).

```mermaid
stateDiagram-v2
  [*] --> REVEALING: round starts, step 1 revealed
  REVEALING --> REVEALING: reveal timer → next step
  REVEALING --> ANSWERING: first valid buzz (reveal paused)
  REVEALING --> FINAL_WINDOW: last step revealed
  FINAL_WINDOW --> ANSWERING: first valid buzz
  ANSWERING --> CLOSED: correct answer (winner)
  ANSWERING --> REVEALING: wrong / no answer in time, steps remain (buzzer locked out, reveal resumes)
  ANSWERING --> FINAL_WINDOW: wrong / no answer in time, all steps revealed
  ANSWERING --> CLOSED: every active participant locked out
  FINAL_WINDOW --> CLOSED: final timer ends (no winner)
  CLOSED --> [*]
```

1. **Start:** the engine loads the round content (server side only). The rules emit `round:start` (game type, `answerKind`, `stepCount`, no clue text) and reveal step 1 with `round:clue`. They schedule the next reveal at `now + revealIntervalMs`.
2. **Reveal:** each reveal timer emits `round:clue { index, clue }`, localized per player. A client never receives a step before it is revealed.
3. **Buzz:** `round:buzz` is accepted when the round is `REVEALING` or `FINAL_WINDOW`, the sender is active and not locked out, and nobody else holds the buzz. The first accepted buzz wins because the engine processes a battle's commands in arrival order. Later buzzes get `BUZZ_TAKEN`. On acceptance: cancel the reveal timer and remember how much of the interval was left; emit `round:buzzed { participantId, answerDeadlineAt }`; schedule the answer timer at `now + answerWindowMs + latencyGraceMs`.
4. **Answer:** only the buzz holder may send `round:answer`, once per buzz. The answer is the typed text, or a number when `answerKind = NUMBER`. The server judges it (`AnswerChecker`, §5.3).
   - **Correct:** record it, `END_ROUND` with the winner. `round:result` reveals every step and the answer to everyone.
   - **Wrong or timed out:** record it; the player is locked out for this round (`attemptsPerPlayer`, default 1). Emit `round:wrong { participantId, answer? }`. Whether the wrong answer is shown is `showWrongAnswers` (DEC-60). Then resume: the next reveal fires after the remaining part of the interval, or after `resumeDelayMs` when that is larger. Emit `round:resumed { nextClueAt }`.
5. **End without a winner:** after the last step, the round stays open for `finalWindowMs` (`FINAL_WINDOW`). If nobody answers correctly by then, or every active participant is locked out, the round closes with no winner and `round:result` shows the answer.
6. **Points (DEC-33, per game type):** the winner gets `points.correct`, plus `points.perUnrevealedStep × steps not yet revealed` when that is non-zero (an early answer is worth more). `points.wrong` (default 0, may be negative) applies to a wrong answer. Everyone else gets 0.
7. **Forfeit during `ANSWERING`:** the buzz is released as a wrong answer with no penalty, and the reveal resumes.

**Content per game type** (prepared by the pipeline, §4):
- `BUZZER`: the question split into `stepCount` reveal segments **per locale, with the same count in every locale**. Arabic and English sentences have different word counts, so revealing "word by word" literally would show the two languages different amounts of the question. The pipeline splits both texts into the same number of meaningful chunks, so both players see the same share of the question at the same time.
- `CAREER`: the spells in order (`clubEntityId`, `fromYear`, `toYear`). Club names are rendered from the answer catalog in each player's locale, so no translation is needed. Loans are kept; consecutive spells at the same club are merged; youth teams are dropped (config in the pipeline).
- `WHO_IS_PLAYER`: an ordered list of clues, each with a `kind` and localized text, hardest first.

**How the engine turns content into steps** (P6.2): one step per spell or clue, in the player's locale.
- `CAREER`: `Sporting CP (2002–2003)` / `سبورتينغ لشبونة (2002–2003)`. An open spell ends with `present` / `حتى الآن`, and a loan adds `, loan` / `، إعارة` inside the brackets. With `showYears` off, only the club and the loan mark are shown. Club names come from the answer catalog.
- `WHO_IS_PLAYER`: the clue text as the pipeline wrote it (07 §5.8).
- `BUZZER`: the steps as written.

### 3.2 Grid (`GRID`, football tic-tac-toe)

Approved on condition that the data supports it. The 2026-11-10 check passed (`07` §4.1).

1. **Board:** 3 row criteria and 3 column criteria. A criterion is `{ kind: CLUB | NATIONALITY | COMPETITION_WON, entityId }`. Rows are clubs; columns are nationalities, with at most one club ("played for both") or honour won (the World Cup, the Ballon d'Or, both carried as `COMPETITION_WON` with a catalog entity of kind `COMPETITION`) among them (`07` §5.8, games UX pass §11.2). Every cell has at least `minAnswersPerCell` valid players, guaranteed by the pipeline. The whole board is sent in `round:start`.
2. **Turns:** players alternate. Round 1 starts with the rock-paper-scissors winner (§9.1, ADR-0023); later rounds follow `firstMoverAfterRound1` (default `ALTERNATE`). The player on turn has `turnMs` to send `grid:claim { cell, answer: { text } }`.
   - Valid when: it is their turn and the cell is free. The text is judged against the cell's valid players (§5.3); naming a player already used on this board is rejected (`PLAYER_ALREADY_USED`).
   - **Correct** (the player fits both criteria): the cell is theirs. `grid:claimed`.
   - **Wrong:** the cell stays free. `grid:missed { cell, participantId, answer? }` (DEC-60). After `attemptsPerTurn` wrong tries (default 1) the turn passes.
   - **Timeout or `grid:skip`:** the turn passes. `skipsPerRound` limits skips; a skip beyond it gives the round to the opponent (as in KickBrain; config, default off).
3. **End:** three cells in a line wins the round (`round:result` with the line). A full board, or `maxTurns` reached, is a draw. At the end everyone sees one valid answer per empty cell (`revealAnswersAtEnd`).
4. **Points:** `points.roundWin`, `points.roundDraw`, plus optional `points.perCell`.
5. **Players:** exactly 2 (DEC-61). A room can start a `GRID` battle only with 2 members.
6. **Details (P6.4):**
   - Who starts round 1 comes from the first-mover phase (§9.1); it was a seeded draw until ADR-0023. Replays still start the same way, because the duel's fallbacks use the seeded random source.
   - A turn number counts every turn started. Starting turn `maxTurns + 1` ends the round as a draw (`MAX_TURNS`).
   - A wrong answer keeps the turn while `attemptsLeft > 0`, with the same deadline; it never uses the player up.
   - `skipsPerRound: null` means unlimited. With a number, the skip after the last allowed one gives the round to the opponent (`SKIP_LIMIT`).
   - A participant who leaves mid-round gives it to the other (`FORFEIT`, no points).
   - Every cell is a slot of `question_answers` (`row * 3 + col`), so `AnswerChecker` judges a claim like any typed answer, with the cell's valid players as the accepted answers.

### 3.3 Bots

Bots exist only in matchmaking (DEC-39), and their behaviour comes from a profile (DEC-43) plus the injected random source, so a battle with a fixed seed replays identically.

| Mechanic | At round start the bot strategy returns | The engine then |
|---|---|---|
| Reveal and buzz | `{ buzzAfterStep: k \| null, answersCorrectly, typingDelayMs }`, from `difficulty`, the profile's skill per difficulty, and `stepCount` | Schedules a buzz after step k is revealed (if nobody else holds the buzz), then the answer after `typingDelayMs`: the correct entity, or a wrong entity of the same kind from the catalog |
| Grid | On each of its turns: `{ cell, answersCorrectly, thinkDelayMs }`. The cell: one that wins, else one that blocks the opponent's line, else the centre, else a random free cell. Correctness comes from the profile's `knowsAnswerByDifficulty`; the delay from `typingDelayMs` | Sends `grid:claim` with the most popular valid unused player, or a wrong player of the same kind |

Bot commands go through `handleCommand` like human commands. Bots never earn ledger points (DEC-41).

## 4. Content shapes

Round content lives in `question-bank` (`02-database.md` §4.6) and comes from bundles (`07` §5.4). One content item = one round. All content is **immutable once it could have been served** (P5.1 versioning rules apply unchanged).

| `gameType` | Content (`content` JSON, validated at import) | Accepted answers (`question_answers`) |
|---|---|---|
| `BUZZER` | `{ answerKind, steps: { en: string[], ar: string[] }, explanation?: {en, ar} }`, equal step counts per locale | 1+ entity ids (slot 0), or `{ number }` in content for `NUMBER` |
| `CAREER` | `{ playerEntityId, spells: [{ clubEntityId, fromYear, toYear \| null, loan }] }` | The player (slot 0) |
| `WHO_IS_PLAYER` | `{ playerEntityId, clues: [{ kind, text: {en, ar} }] }` | The player (slot 0) |
| `GRID` | `{ rows: [criterion ×3], cols: [criterion ×3] }` | For each cell (slot 0..8), every valid player id |
| `MINES` | `{ criteria: [criterion ×2] }` (§10.4) | Slot 0: every player of the category |
| `AUCTION` | `{ lists: [{ kind, title } ×3] }` (§11.4) | Slots 0..2: every name of each list |

`answerKind` is `PLAYER`, `CLUB`, `NATIONAL_TEAM`, `COUNTRY`, `COMPETITION`, `COACH`, or `NUMBER`. Catalog entities of kind `COUNTRY` also name the nationality criteria of `GRID`. The client uses it to filter suggestions; it gives nothing away.

## 5. Answer catalog and typed answers (DEC-55)

### 5.1 What it is
A list of football entities a typed answer can be, with names in both languages: `answer_entities` (id, external ref such as `wikidata:Q11571`, kind, `names {en, ar}`, `popularity`, normalized `search_forms`, distinctive `name_words`) and `answer_entity_aliases` (alternative names per locale: "CR7", "رونالدو", "كريستيانو"). It is imported from the bundle with the content (`07` §5.4) and **stays on the server** (ADR-0021): it judges typed text and gives names to events. The pipeline guarantees that every accepted answer is in the catalog.

### 5.2 What the player does
The player types the answer and sends it. **No suggestions are shown** (ADR-0021, DEC-55). The app sends `{ text }` (at most `answers.maxLength` characters) or `{ number }`. The app never receives the accepted answers or the catalog.

### 5.3 Judging an answer
`AnswerChecker.judgeTypedText(contentId, slot, text, rules)` compares the text **only with the accepted answers of that slot**:

1. **Normalize** the text (`07` §5.7). Empty: rejected with `EMPTY_ANSWER`, no attempt used.
2. **Exact match** with a form of an accepted answer: `CORRECT`.
3. **Exact match** with a full name or alias of **another** entity of the round's `answerKind`: `WRONG`, and that entity is the shown wrong answer (`تشابي` is Xabi Alonso, not a typo of `تشافي`).
4. **Within the typo tolerance** of a form of an accepted answer: `CORRECT`.
5. Otherwise `WRONG`, with nothing to show.

- **Forms of an entity:** its full names (`ar`, `en`), its aliases, and each distinctive single word of its names: at least 3 letters, shared by at most `answers.singleWordMaxSharedBy` entities of the same kind (default 15; `name_words`, computed by the pipeline over the whole knowledge base). `ليونيل` counts alone for Messi; `محمد` does not count alone for Mohamed Salah.
- **Typo tolerance:** edit distance in letters (one letter added, missing, changed, or two neighbours swapped is one edit), by the form's letter count without spaces: `answers.typoTolerance`, default up to 3 letters exact, 4-7 letters 1 edit, 8+ letters 2 edits. `ميسب`, `مبسي` and `ميسيي` are one edit from `ميسي`.
- **`GRID`:** the accepted answers are the cell's valid players. When the text fits several: the closest first, then one not used on this board, then the most popular. Only used players fit: `PLAYER_ALREADY_USED`.
- **Result:** `{ verdict: CORRECT | WRONG, entityId | null, match: EXACT | TYPO | OTHER_ENTITY | NONE }`. The engine records the text, the entity and `match` on the action (for tuning the tolerance), and never shows the raw text to other players (DEC-60 shows only an `OTHER_ENTITY` match).
- **Bots** answer with an entity id inside the server; they skip text judging.
- A `NUMBER` answer is compared by the game rules with `answerNumber` from the round content.

### 5.4 What `question-bank` gives the engine (P5.2b)
The interface is in `01-modules.md` §2.6. All of it is server side; the game rules decide what each event shows.

- **`ContentSelector.pickContentIds(criteria)`** returns up to `count` random content ids that pass every check in its criteria:
  - **`gameType` and `count`:** that game type, at most that many ids.
  - **`locales`:** available in every one of them.
  - **`excludeContentIds`:** none of these ids.
  - **`difficulties`, optional:** only these difficulties.
  - **`minAnswersPerSlot`, optional (`GRID`):** every cell has at least that many accepted answers.
  - **Always:** `PUBLISHED`, and not expired (`valid_until` checked with the database clock).

  It returns fewer ids when the bank is short; the difficulty mix is the caller's (`selection.difficulties` config).
- **`ContentSelector.pickContentIdsInGivenOrder(criteria, candidateContentIds)`** returns, in the candidates' order, the first `count` of them that pass the same checks (no `excludeContentIds`). `battles` uses it when the first call came back short: the candidates are the players' seen questions, longest ago first, so the refill repeats what they are least likely to remember (DEC-44). The order is `ORDER BY random()`, which reads every matching row: fine for a bank of thousands. Revisit above about 100k rows per game type.
- **`RoundContentQuery.getContentForEngine(contentId, locales)`** returns the content with every catalog `externalRef` replaced by the entity id, texts only in the requested locales, and the accepted answers per slot (for the reveal at the end of a round). Any status: a battle keeps playing the content it picked at creation, even if that content is disabled later.
- **`AnswerCatalogQuery.findEntitiesByIds(ids)`** returns names in both locales, because one battle can have players of both languages.
- **`QuestionBankFacade.disableQuestion(id, reason)`** is used by the CLI now and by moderation later. Selection skips the content at once.

### 5.5 `GET /v1/answer-catalog` (removed)
Built in P5.2 for on-device search. With no suggestions (ADR-0021) the app does not need the catalog, so P6.6 removed the endpoint and its in-memory gzip cache.

### 5.6 Publishing and disabling (CLI)
- **`questions:publish <bundleVersion>`:**
  - Every `APPROVED` question of that bundle becomes `PUBLISHED`, with `published_at` set.
  - `DRAFT` questions are counted as "waiting for review" and stay as they are.
  - Writes one `QuestionsPublished { batchId, publishedCount }` event.
  - Running it again publishes nothing new and writes no event.
  - `--include-drafts` also publishes `DRAFT` questions. It is for development bundles only, and is refused when `NODE_ENV=production` (`07` §5.8).
- **`questions:disable <questionId> --reason <text>`:**
  - The question becomes `DISABLED` with that reason, and a `QuestionDisabled { questionId, reason }` event is written.
  - A question that is already disabled stays as it is, with no event.
  - An unknown id is an error.

### 5.7 Question stats and reports (P6.5c)

**Stats** feed difficulty calibration later (`calibrated_difficulty`, a future job). They count **humans only**: a bot's answers come from its profile, not from knowing football.

- `BattleCompleted.questionResults` has one item per round: `{ questionId, roundNo, endReason, served, solved, wrongAnswers, stepsRevealed }`.
  - `served`: the round started (a battle ended by forfeit has rounds that never did).
  - `solved`: a human won the round. In reveal games that is the correct answer; in `GRID` it is the round's winner.
  - `wrongAnswers`: wrong `ANSWER` and `GRID_CLAIM` actions by humans.
  - `stepsRevealed`: how far the reveal got (reveal games).
- The `question-bank` handler (queue `question-bank`, subscriber `question-bank.update-question-stats`) inserts the battle id into `question_stats_applied` and, only when that insert is new, adds each served round to `question_stats` in the same transaction. Here an increment is safe: the dedup row and the increments commit or roll back together.
- `ABANDONED` and `CANCELLED` battles write no `BattleCompleted`, so they add no stats.

**Reports:** `POST /v1/questions/{questionId}/reports { reason }`, for a player who thinks a question is wrong.

- **Only content the caller was served:** a round of a battle they took part in, with `started_at` set. Anything else, including an unknown id, is `404 QUESTION_NOT_FOUND`, so the endpoint cannot be used to probe question ids.
- **One report per player per question:** a repeat changes nothing and answers `204` again (idempotent). `reason` is free text, 1 to 500 characters.
- **Where it lives:** the controller is in `battles`, the only module that knows what was served (`question-bank` cannot call `battles`: that would be a cycle). It checks the served rule, then calls `QuestionReports.reportQuestion`, which writes `question_reports`, owned by `question-bank`.
- **Moderation:** `npm run cli -- questions:reports` lists the most reported questions with their latest reasons; an operator then uses `questions:disable`. There is no automatic disabling: a threshold would be a product rule nobody has decided.

## 6. Configuration (per game type)

Stored in the battle config by game type, snapshotted on the battle row at creation (as today). Dev seeds use obviously fake `DEV_ONLY` values. Product values are picked at playtesting.

| Key | Applies to | Decision |
|---|---|---|
| `roundCount` | all | DEC-31 |
| `revealIntervalMs`, `resumeDelayMs`, `answerWindowMs`, `finalWindowMs`, `attemptsPerPlayer` | reveal and buzz | DEC-54 |
| `turnMs`, `attemptsPerTurn`, `skipsPerRound` (`null` = unlimited), `maxTurns`, `minAnswersPerCell`, `revealAnswersAtEnd`, `points.roundWin`, `points.roundDraw`, `points.perCell` | grid | DEC-54, DEC-61 |
| `showWrongAnswers` | all | DEC-60 |
| `answers.maxLength`, `answers.typoTolerance` (letters → edits), `answers.singleWordMaxSharedBy` | all typed answers | DEC-55 |
| `showYears` | `CAREER` | DEC-54 |
| `burying.*`, `hearts`, `ownMine`, `detector.*`, `points.perSafeAnswer` | `MINES` (§10.6) | DEC-72, DEC-73, DEC-75 |
| `targetScore`, `pickMs`, `bidding.*`, `proof.*`, `allIn.maxWrong`, `steal.*`, `points.allInWin` | `AUCTION` (§11.6) | DEC-76, DEC-77 |
| `room.difficultyLevels` (`EASY`, `MEDIUM`, `HARD` → difficulty ranges) | rooms | DEC-64 |
| `points.*` | all | DEC-33 |
| `latencyGraceMs`, `readyTimeoutMs`, `reconnectGraceMs`, `betweenRoundsMs` (pause after `round:result`) | engine | DEC-32 |
| `matchmaking.botFallbackAfterMs`, `tickMs`, `queueDisconnectGraceMs` | matchmaking | DEC-39 |
| `bots.profiles.*` (`knowsAnswerByDifficulty`, `guessChance`, `buzzAtShareOfSteps`, `reactionDelayMs`, `typingDelayMs`) | bots | DEC-43 |
| `selection.difficulties` | all | DEC-44 |

### 6.1 Leaderboard points (the `BATTLE` rule set, P6.5)

The in-game `score` (`points.*` above) decides placements inside one battle. **Ledger points** are what a battle adds to the `BATTLES` leaderboards. They come from the active `BATTLE` scoring rule set (`scoring_rule_sets`, stored by `points`), not from the battle config file, because every ledger entry records the rule set that produced it.

```json
{ "modes": {
    "matchmakingVsHuman": { "pointsByOutcome": { "WIN": 30, "DRAW": 10, "LOSS": 0 }, "forfeitWinEarnsPoints": true },
    "matchmakingVsBot":   { "pointsByOutcome": { "WIN": 0, "DRAW": 0, "LOSS": 0 }, "forfeitWinEarnsPoints": false },
    "room":               { "pointsByOutcome": { "WIN": 0, "DRAW": 0, "LOSS": 0 }, "forfeitWinEarnsPoints": false } } }
```

- **Values:** `DEV_ONLY` placeholders (DEC-33), except vs bot and room, which earn nothing (DEC-41). Points are whole numbers ≥ 0: a lost battle never removes leaderboard points (negative values would need a decision).
- **Who computes:** `battles` (the ledger only records, 01 §2.9). At creation the engine reads the active rule set, keeps the section for the battle's mode in the config snapshot and stores `battles.rule_set_id`. A rule set activated during a battle applies from the next battle; past battles keep their points.
- **At completion:** each human gets `pointsByOutcome[outcome]`, and 0 for a win by forfeit when `forfeitWinEarnsPoints` is false. Bots never get points. `CANCELLED` and `ABANDONED` battles have no placements and no points.
- **No active rule set:** the battle plays normally, `rule_set_id` stays NULL, every human gets 0 and the API logs a warning. Production activates one before launch.
- **Activation:** `npm run cli -- battles:activate-rule-set <file>`. `battles` validates the shape; `points` stores it as the next version and retires the previous `ACTIVE` one in the same transaction, and writes `ScoringRuleSetActivated`. Activating a config equal to the active one changes nothing. Dev file: `apps/backend/config/scoring/battle.dev.json`.
- **To the ledger:** `BattleCompleted` carries `ruleSetId`, `endReason` and each participant's `points`. The `points` handler writes one `point_entries` row per human with points > 0, then `PointsRecorded`. `battle:completed` tells each player `you.points`; `pointsPending` is true when they are above 0.

## 7. Fairness and abuse

- **The client never holds what it should not show:** unrevealed steps, accepted answers, valid grid answers. Snapshots on resync contain only revealed steps.
- **Buzz order is server arrival order.** A player on a slower network buzzes "later". Accepted for v1.0. Measure buzz-to-receive delays (`battle_buzz_latency_ms` from client timestamps, used for metrics only, never for ordering) before deciding whether compensation is needed.
- **Answer lookups:** a cheater could search the web during the answer window. The window is short by design (`answerWindowMs`). Not solvable on the client; accepted.
- **Monetization hook:** starting play still goes through the two entry use cases only (ADR-0016).

## 8. Question topics and difficulty in private rooms (ADR-0020, DEC-64)

- **Topics:** every round carries `topics` (07 §5.9), separate from its `category`. "General" plays everything.
- **Room setup:** in `LOBBY` the host sets `topics` (empty = General) and `difficultyLevel` (`MIXED`, `EASY`, `MEDIUM`, `HARD`; ranges in `room.difficultyLevels`). Members see them in `room:updated`. The battle snapshots them into `battles.config.roomFilters` (`{topics, difficulties}`).
- **Selection:** `ContentSelector.pickContentIds` gets `topics` (any of them) and the level's `difficulties`. Seen questions are still skipped inside the filter, and the refill takes seen questions that match the filter (DEC-44).
- **Availability:** `GET /v1/battle-topics?gameType=` lists topics with published content in the caller's locale and counts per level, so the app only offers choices that can fill a battle. A room start that cannot fill `roundCount` rounds fails with `409 NOT_ENOUGH_CONTENT` and changes nothing.
- **Random matchmaking** stays unfiltered (DEC-65).

### 8.0 Game setup (ADR-0032, design 2026-11-29)

Tapping a game's card in العب opens the **game setup** screen: rounds, topics (category) and level for that one game, then a private room is created with them. It is the room machinery above with one segment: no new endpoint. Levels are the room levels (`MIXED`, `EASY`, `MEDIUM`, `HARD`), rounds go from 1 to `maxRoundsMultiplier` × the game's official count, and topics are offered only where `GET /v1/battle-topics` lists some.

### 8.1 P8c build (design 2026-11-24)

- **Storage (question-bank):** `questions.topics text[]` with a GIN index (02 §4), and a `question_topics` table (slug, en/ar names) filled from the manifest like `question_categories`. Re-importing a bundle updates its rounds' topics.
- **Selection:** the content filter gets `topics` next to `difficulties`; SQL `q.topics && $topics` (any of them, DEC-64 b) on the GIN index. Empty topics = no filter.
- **Several topics per room,** at most `rooms.maxTopics` (config, default 5). `PATCH /v1/battle-rooms/{id}` refuses an unknown slug or too many with `400 INVALID_TOPICS`; the slugs are checked against `question_topics`.
- **Room level and topics together:** both filters apply. A game with `selection.followsRoomLevel: false` (IMPOSTER, §18.7) still follows the room's topics: an IMPOSTER room on `la-liga` plays La Liga players.
- **Counts:** `GET /v1/battle-topics?gameType=` counts PUBLISHED, enabled rounds of that game type in the caller's locale per topic and per level (`MIXED` = all). Topics with no round are left out. Seen questions are not subtracted: the count says what exists, and a start still fails with `NOT_ENOUGH_CONTENT` when nothing can be picked. For a game that ignores the room level, every level shows the `MIXED` count.
- **The battle snapshot** already stores the room's filters (`battles.config.selection`); `play-state` and the room view show `topics`.
- **Not in P8c:** topics in random matchmaking (DEC-65), topic leaderboards, screens.
- **As built (2026-11-24):**
  - Import: a line's `topics` stay outside `content`, so a new tag changes no content hash and makes no new version; a re-import updates the tags of rounds it keeps as they are. A line with a topic the manifest does not list, or a topic twice, fails the import.
  - Selection: `ContentFilter.topics`; `room.config.topics` reaches `pickContent` for every segment, next to the level. The snapshot is `battles.config.roomFilters` (room battles only; random battles have none), not `config.selection` as designed.
  - `PATCH` refuses an unknown slug, a slug twice, or more than `rooms.maxTopics` with `400 INVALID_TOPICS`; `topics: []` goes back to General.
  - `GET /v1/battle-topics` (`RoomTopicsQuery` in `battles`, `TopicQuery` in `question-bank`) counts in the caller's **account** locale, the one battles pick content in, and names topics in it. Counts follow the engine: `MIXED` keeps the game's own `selection.difficulties`, a level replaces them, a GRID counts only boards that pass `minAnswersPerCell`. A disabled game lists nothing.

## 9. New game types: shared pieces (N0, DEC-68, ADR-0023)

Each new game gets its own section after this one when its N phase starts (rules, state diagram, content shape, bot, config, open rules as DECs; `MINES` is §10, `AUCTION` §11). This section holds only what several of them share.

### 9.1 Who starts: rock-paper-scissors

For a game type with `firstMover: "RPS"` the engine adds a phase between `WAITING_READY` and round 1. It is engine work: the rules only receive `RoundSetup.firstMoverId`.

```mermaid
stateDiagram-v2
  [*] --> PICKING_FIRST: everyone ready
  PICKING_FIRST --> PICKING_FIRST: both picked, tie, replays left
  PICKING_FIRST --> ROUND_1: both picked, a winner
  PICKING_FIRST --> ROUND_1: tie after maxReplays → seeded draw
  ROUND_1 --> [*]
```

1. The server emits `battle:rps-start { attempt, pickDeadlineAt }` to both players.
2. Each player sends `battle:rps-pick { choice: ROCK | PAPER | SCISSORS }` once per attempt. The server keeps the picks secret: no event says who has already picked.
3. When both have picked, or `pickDeadlineAt` passes, the server emits `battle:rps-result { attempt, picks: [{ participantId, choice, auto }], winnerId | null }`. A missing pick is drawn from the seeded random source and marked `auto: true`.
4. A tie with replays left starts the next attempt. A tie after `rps.maxReplays` replays ends the phase with a seeded draw (`winnerId` set, `decidedBy: "DRAW"`).
5. Bots pick from the seeded random source after a human-like delay (`rps.botPickDelayMs`).
6. The outcome is stored on `battles.first_mover` (picks per attempt, winner, how it was decided), so the start replays identically and can be audited.
7. Later rounds: `firstMoverAfterRound1` per game type, `ALTERNATE` (default), `LOSER_STARTS` or `RPS_EACH_ROUND` (DEC-71).
8. Rooms with 3 or more players: a seeded random order instead of a duel (DEC-70).
9. Forfeit during the phase: the battle ends as a forfeit, as in any other phase.

Config (per game type): `firstMover` (`RPS` | `RANDOM` | `NONE` for games where everyone plays at once, like `VAULT` and `THREAD`), `rps.pickMs` (default 5000), `rps.maxReplays` (default 2), `rps.revealMs` (how long a result shows before the next attempt or round 1, default 2000), `rps.botPickDelayMs` (`{ min, max }`, never sent to clients), `firstMoverAfterRound1` (required unless `firstMover` is `NONE`; `RPS_EACH_ROUND` needs `RPS`). The boot check refuses a game type with `RPS` and no `rps` section.

Implementation notes (N0, built 2026-11-19):
- The duel is pure domain (`battles/domain/first-mover/`); `LiveBattle` runs it as the engine status `PICKING_FIRST`. The database keeps `battles.status = IN_PROGRESS` during the phase.
- `battles.first_mover` holds an array with one entry per decided round: `{ beforeRound, winnerId, decidedBy: RPS | DRAW | RANDOM | ALTERNATE | LOSER_STARTS, attempts? }`.
- During the phase, `battle:snapshot` carries `firstMover: { attempt, pickDeadlineAt, youPicked, attempts }`; afterwards `firstMover: { participantId }`.

| Game type | `firstMover` | Why |
|---|---|---|
| `GRID`, `MINES`, `HEX`, `TIME_MACHINE`, `AUCTION`, `ONE_TWO`, `BRIDGE`, `SIEGE` | `RPS` | One player moves, picks, bids or passes first |
| `VAULT`, `THREAD`, `LINEUP`, `RADAR` | `NONE` | Both players race on the same content at the same time (`RADAR`: each on the other's hidden player) |
| `EXCLUSIVE` | `NONE` | Everyone writes at the same time; the captain order is part of the battle |
| `FORGED` | `NONE` | Both players forge and check at the same time (§26.3) |
| Reveal and buzz | `NONE` | The first buzz decides, not a turn order |

### 9.2 Shared rule helpers

Plain TypeScript in `battles/domain/games/shared/`, called by each game's own rules (ADR-0023). They are values plus pure functions with the clock passed in, unit-tested once. Each helper is written in the N phase of the first game that uses it (`UsedAnswers`, `Hearts` and `SecretChoices` with N1 `MINES`), so its shape comes from a real caller, not a guess.

| Helper | State it keeps | Config | Used by |
|---|---|---|---|
| `LockoutLadder` | wrong tries per player, locked-until time | `lockoutMs: number[]` (last value repeats) | `VAULT`, `HEX`, `THREAD` |
| `HintSchedule` | which hints are out | `hints: { firstAtMs, everyMs, max }` | `VAULT` (answer leaks), `THREAD` (first letter), `LINEUP` (first letters) |
| `UsedAnswers` | entity ids named this round (or this battle, through `carryOver`) | `repeatCountsAsWrong: boolean` | `MINES`, `AUCTION`, `LINEUP`, `HEX`, `ONE_TWO` (battle-wide), `BRIDGE`, `SIEGE` (battle-wide) |
| `Hearts` | lives per player | `hearts: number` | `MINES`, `TIME_MACHINE` |
| `SecretChoices` | choices per player before play | `secretChoices: { count, deadlineMs }` | `MINES` |

### 9.3 Hidden information

- A snapshot or event never carries another player's secret choices, typed answers that the game keeps private, or anything not yet revealed. This is already the rule for clues (§2.3); each new game adds a test that renders every event for the opponent and finds no hidden value.
- Per game: `MINES` hides the opponent's mines until one explodes. `THREAD` shows the opponent's room number only. `VAULT` shows the opponent's attempt count only. `AUCTION` bids are public. In `LINEUP`, which shown name is the fake is hidden until someone accuses it or the round ends. `RADAR` shows the opponent's readings as colours only, never the guessed names or values (§22.2). `EXCLUSIVE` shows only how many slots each player filled and whether they locked, until the reveal (§23.2).

### 9.4 Order of work

N0 (this section and the first-mover phase in the engine, built 2026-11-19) comes first; the helpers arrive with their first game. Then N1 `MINES` (data ready today), N2 `AUCTION`, N3 `VAULT`, N4 `HEX`, N5 `LINEUP`, then N8 `ONE_TWO` (its data exists today), N9 `BRIDGE` (on the same link graph), N6 `TIME_MACHINE`, N7 `THREAD` (ROADMAP track N). Each N phase writes its own section (§10 onward) before any code.


## 10. `MINES` (لغم, N1)

Chosen by the product owner on 2026-11-17 (DEC-68; demo page: https://claude.ai/artifact/YKW4nz4GNuJsgaaavhW64X). Each player secretly buries mines among the answers of a category, then the two take turns naming answers without stepping on the other's mines. The data exists today: careers and citizenships from D.1.

### 10.1 A round

```mermaid
stateDiagram-v2
  [*] --> BURYING: round:start
  BURYING --> TURNS: both buried all mines, or buryDeadlineAt
  TURNS --> TURNS: answer or timeout, the turn passes
  TURNS --> [*]: a player has no hearts, no safe answer left, maxTurns, or a forfeit
```

1. **Category:** two criteria that every accepted answer meets: `CLUB` plus `NATIONALITY` (citizenship, as in `GRID`) or `DECADE` (a spell at the club in those ten years) (DEC-74). The generator keeps categories with `20`–`40` answers (§10.4). `round:start` shows the category, `answerCount` and `minesPerPlayer`.
2. **Burying (`BURYING`):** each player buries `burying.minesPerPlayer` mines (default 3) within `burying.ms` by typing answers of the category, one per command. The server judges each one like any typed answer (§5.3).
   - A name outside the category is refused (`NOT_IN_CATEGORY`) and uses one of `burying.maxWrongTries`: without a cap, burying would be a free check of which names are valid. After the cap, further tries are refused (`NO_TRIES_LEFT`).
   - Burying the same player twice is refused (`ALREADY_BURIED`, no try used). A buried mine cannot be swapped in N1.
   - The phase ends early when both have buried all their mines. At the deadline, empty slots are filled from the category with the seeded random source and marked `auto` (DEC-73).
   - The opponent gets no event while you bury. Both players may bury the same player; the name is then a mine for each of them.
3. **Turns (`TURNS`):** round 1 starts with the rock-paper-scissors winner (§9.1); later rounds follow `firstMoverAfterRound1` (default `ALTERNATE`). Turns alternate, also after a lost heart. The player on turn has `turnMs` to send one answer.
4. **Judging an answer**, checked in this order:

   | The text matches | Outcome | Effect |
   |---|---|---|
   | nothing in the category | `WRONG` | −1 heart |
   | a player already said this round (safe or exploded) | `REPEATED` | −1 heart (`UsedAnswers` with `repeatCountsAsWrong`) |
   | one of the speaker's own live mines | per `ownMine` (DEC-72) | `REJECT` (default): refused with `OWN_MINE`, the turn and its clock go on, nothing is revealed. `COSTS_HEART`: outcome `OWN_MINE`, −1 heart, the mine stays hidden |
   | an opponent's live mine | `MINE` | The mine explodes: −1 heart; everyone sees the player and who buried it; the name counts as said |
   | any other player of the category | `SAFE` | `points.perSafeAnswer`; the name counts as said |
   | no answer by `turnDeadlineAt + latencyGraceMs` | `TIMEOUT` | −1 heart |

   After every outcome except a refusal, the turn passes. A name buried by both players is caught by the own-mine check first, so with `REJECT` neither of them can say it.
5. **Mine detector:** `detector.usesPerBattle` (default 1). On your turn, `mines:scan` with a name costs `detector.costMs` of your turn (a deadline already passed is a timeout). Only you get the result: `MINE` when the name is a live mine of the opponent, otherwise `CLEAR`, also for a wrong or already said name (the detector finds mines; it does not check answers). The opponent sees that you scanned and your new deadline, never the name or the result. The turn goes on.
6. **Round end:**
   - A player loses the last heart: the other wins the round (`LAST_HEART`).
   - The player on turn has no safe answer left (every unsaid answer is a live mine), or turn `maxTurns + 1` would start: the player with more hearts wins, then more safe answers this round, else a draw (`NO_SAFE_ANSWERS`, `MAX_TURNS`; DEC-75).
   - A participant leaves: the other wins (`FORFEIT`, no points).
   - Every mine is then revealed (who buried it, exploded or not, `auto`), with up to `revealAnswersAtEnd` unsaid answers.
7. **Hearts:** `hearts` per player (default 3), full again each round.
8. **Points:** `points.roundWin`, `points.roundDraw`, `points.perSafeAnswer`.
9. **On screen:** `answersLeft` (unsaid answers of the category, mines included) and `minesLeft` per player (not yet exploded) are public, so the app shows "safe answers left ≈ answersLeft − both minesLeft". It is approximate on purpose: the exact count would tell the players when they buried the same name.
10. **Players:** exactly 2 in N1. Rooms with 3 or more players (P8) would explode a mine for anyone except who buried it, with a seeded turn order (DEC-70); not built in N1.

### 10.2 Hidden information

- A live mine reaches only the player who buried it (the `mines:bury` ack, their own copy of the first `mines:turn`, their snapshot) until it explodes or the round ends. A private event would leave a `seq` gap for the other player and force a resync, so private results travel in acks or in per-viewer copies of a shared event.
- No event tells the opponent how many mines you have buried so far, and a scan result goes only to the scanner.
- The bot strategy never receives the human's mines; it can step on them like anyone.
- Test (§9.3): render every event and snapshot of a round for the opponent and find no live mine's entity id or name.

### 10.3 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `mines:bury { roundNo, answer: { text } }` | Bury one mine; the ack carries your mines so far and `wrongTriesLeft` |
| C→S | `mines:answer { roundNo, answer: { text } }` | Your turn's answer |
| C→S | `mines:scan { roundNo, answer: { text } }` | Use the detector |
| S→C | `round:start` | Category, `answerCount`, `minesPerPlayer`, `buryDeadlineAt` |
| S→C | `mines:turn` | Whose turn, `turnDeadlineAt`, `turnNo`; the first one (burying closed) carries each viewer's own final mines, `auto` ones included |
| S→C | `mines:answered` | Outcome, the player named (wrong text only with `showWrongAnswers`), who buried an exploded mine, hearts, `answersLeft`, `minesLeft` |
| S→C | `mines:scanned` | Who scanned and the new deadline; `result` only for the scanner |
| S→C | `round:result` | `reveal: { reason, mines, sampleAnswers }` |

### 10.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `MINES` | `{ criteria: [{ kind: "CLUB", entityId }, { kind: "NATIONALITY", entityId } \| { kind: "DECADE", fromYear }] }` | Slot 0: every player of the category, most popular first |

Generator (`kb bundle --mines N`, 07 §5.8):
- **Category answers:** catalog players with a spell at the club and that citizenship, or with a dated spell at the club that overlaps `fromYear`..`fromYear + 9` (an open spell runs to today). Undated spells never count for a decade. Years before the player turned 17 do not count, and a spell that ended before then puts him in no category: Wikidata often stores youth years on the senior club's item (Marc-André ter Stegen at Gladbach "1996–2010").
- **Clubs:** only the `--mines-clubs` most popular clubs of the catalog (default 100), so players know the names. Without the limit most categories are small clubs nobody can name (1,076 categories, 764 of them difficulty 5).
- **Size:** kept only with `--mines-min-answers` to `--mines-max-answers` answers (default 20 to 40). Measured on 2026-11-19: 123 categories (87 club × nationality, 36 club × decade; a big club has more than 40 players in a decade).
- **Difficulty:** from the popularity of the category's answers (the median sitelinks band of §5.8): famous names make an easy round.
- **Key:** `mines:<club qid>:nationality:<country qid>` or `mines:<club qid>:decade:<fromYear>`.
- **Variety:** a club appears in at most a few categories of one bundle.

### 10.5 Bot

- **Burying:** `minesPerPlayer` players of the category, drawn with the seeded random source, after a human-like delay.
- **Turn:** after `typingDelayMs`, with the chance `knowsAnswerByDifficulty[difficulty]` it names the most popular unsaid player of the category that is not its own mine. Otherwise it sends a wrong player of the same kind, or lets the turn time out (`guessChance`).
- **Detector:** bots do not use it in N1.

### 10.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` | 1 | DEC-31 |
| `firstMover`, `firstMoverAfterRound1`, `rps.*` | `RPS`, `ALTERNATE` | §9.1, DEC-71 |
| `burying.minesPerPlayer`, `burying.ms`, `burying.maxWrongTries` | 3, 20000, 3 | DEC-73 |
| `turnMs`, `maxTurns` | 10000, 60 | DEC-54 |
| `hearts` | 3 | DEC-75 |
| `ownMine` (`REJECT` \| `COSTS_HEART`) | `REJECT` | DEC-72 |
| `detector.usesPerBattle`, `detector.costMs` | 1, 3000 | DEC-75 |
| `revealAnswersAtEnd`, `showWrongAnswers` | 5, true | DEC-60 |
| `points.roundWin`, `points.roundDraw`, `points.perSafeAnswer` | 3, 1, 1 | DEC-33 |

### 10.7 How it fits the engine

- **Rules:** pure `battles/domain/games/mines-rules.ts`; `MinesRoundRunner` wraps them like `GridRoundRunner` (§2.4). The engine gets no `if (gameType === "MINES")`.
- **Helpers (§9.2), in `battles/domain/games/shared/`:** `UsedAnswers` (entity ids said this round; for `MINES` a repeat always costs a heart, so no config), `Hearts` (`giveEveryoneHearts`, `loseHeart`, `hasHeartsLeft`), `SecretChoices` (`startSecretChoices`, `addSecretChoice`, `findSecretChoiceRejection`, `fillMissingSecretChoices` with the random source).
- **Detector across rounds:** a round can hand opaque state to the next one (`carryOver` on the round result, given to the next runner). The engine stores it without reading it. `MINES` passes the detector uses left; `TIME_MACHINE` and `AUCTION` will need the same.
- **Actions (`battle_round_actions.kind`):** `MINE_BURY` (the typed entity; `is_correct` = in the category), `MINE_AUTO_BURY`, `MINE_ANSWER` (`is_correct` = safe), `MINE_HIT` (stepped on a mine), `MINE_SCAN` (`is_correct` = a mine), `TURN_TIMEOUT`. `kind` is text, so no migration; question stats count a wrong `MINE_ANSWER` as a wrong answer.
- **Acks with data:** a round command may return an accepted ack with `data` (`RoundCommandOutcome`); `mines:bury` uses it.
- **Judging:** `AnswerChecker` with slot 0 as the accepted answers, as for a `GRID` cell.
- **Snapshot `currentRound`:** `phase`, `buryDeadlineAt`, your mines (`exploded`, `auto`), `wrongTriesLeft`, the exploded mines of others, every said name with its outcome (names hidden as in `mines:answered`), hearts, the turn and its deadline, `detectorUsesLeft`, `answersLeft`, `minesLeft`.

## 11. `AUCTION` (المزاد, N2)

Chosen by the product owner on 2026-11-18 (DEC-68; demo page: https://claude.ai/artifact/K9M3P4DBCKH9naFvG9jBbx). Each round offers a list ("Liverpool scorers in the 2018-19 Champions League"). The two players bid on how many names of it they can say; the last bidder must prove it live, and a bust gives the other player a chance to steal the round. First to 3 round wins.

### 11.1 A round

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (3 lists)
  PICKING --> BIDDING: a list is picked, or pickDeadlineAt
  BIDDING --> BIDDING: a raise, the turn passes
  BIDDING --> PROVING: a call, a bid of the whole list, or a timeout after a bid
  PROVING --> [*]: enough correct names (PROVED)
  PROVING --> STEALING: too many wrong names, or proofDeadlineAt (bust)
  STEALING --> [*]: a correct unsaid name (STOLEN), or wrong names or stealDeadlineAt (BUST)
```

1. **Three lists:** a round's content is a lot of 3 lists (§11.4); `round:start` shows each one's title and answer count (DEC-76: the count is shown).
2. **Who picks:** round 1, the rock-paper-scissors winner (§9.1); later rounds, the loser of the last round (`firstMoverAfterRound1: LOSER_STARTS`). After a round nobody won, the pick passes to the other player.
   - The picker has `pickMs` to send `auction:pick`; at the deadline the server picks with the seeded random source (`auto`).
3. **Bidding:** the picker opens.
   - Each turn lasts `bidding.turnMs`.
   - The opening bid is at least `bidding.minOpeningBid` (DEC-76: 1); every raise is higher than the current bid, and no bid is above the list's answer count.
   - From the second turn on, a player may call (`auction:call`, "اتفضل ورّيني") instead of raising.
   - A bid equal to the answer count is the all-in ("كله يا عم"). Nobody can raise it, so the proof starts at once.
   - The opener's timeout opens with the minimum bid; any later timeout counts as a call.
4. **Proof:** the last bidder (the prover) has `proof.ms` to type that many different names of the list, one `auction:answer` at a time. Both players see every name live.
   - A correct unsaid name fills a slot. A wrong name, or one already said, is a strike (`UsedAnswers` with repeats counted as wrong).
   - Reaching the bid wins the round (`PROVED`).
   - `proof.maxWrong` strikes (`allIn.maxWrong` for an all-in, DEC-77), or the deadline, is a bust.
5. **Steal:** after a bust the other player has `steal.ms` to name `steal.names` unsaid names (DEC-76: 1).
   - Success wins them the round (`STOLEN`).
   - A wrong name ends the steal at once. A wrong name or the deadline leaves the round with no winner (`BUST`, DEC-77).
6. **Round points:**
   - `points.roundWin` for `PROVED` or `STOLEN`;
   - `points.allInWin` for a proved all-in (the demo: it counts as 2 rounds).
7. **End of the battle:** the first player whose score reaches `targetScore` (3) wins; `roundCount` is only the most rounds a battle can have (7: rounds can end with no winner). If the rounds run out first, scores decide as usual (DEC-77).
8. **Reveal:** at the end of every round, all names of the list, marked with who said them; the unsaid ones are the "how did I forget him!" moment.
9. **Players:** exactly 2.

### 11.2 Hidden information

Nothing is secret between the players: titles, counts, bids and every typed name are public, as on the demo. Only the accepted answers stay on the server until the reveal (§7).

### 11.3 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `auction:pick { roundNo, list: 0..2 }` | The picker chooses a list |
| C→S | `auction:bid { roundNo, amount }` | Open or raise |
| C→S | `auction:call { roundNo }` | "اتفضل ورّيني" |
| C→S | `auction:answer { roundNo, answer: { text } }` | A name, during the proof (prover) or the steal (the other player) |
| S→C | `round:start` | The 3 lists (title, answer count), the picker, `pickDeadlineAt` |
| S→C | `auction:picked` | The chosen list, `auto` |
| S→C | `auction:turn` | Whose bidding turn, the current bid, `turnDeadlineAt` |
| S→C | `auction:bid` | A bid, `allIn` |
| S→C | `auction:proof` | Prover, amount, `maxWrong`, `proofDeadlineAt`; also how it started (call, all-in, timeout) |
| S→C | `auction:answered` | Phase (`PROOF` \| `STEAL`), outcome (`CORRECT` \| `WRONG` \| `REPEATED`), the name (wrong names only with `showWrongAnswers`), found so far, strikes |
| S→C | `auction:steal` | Stealer, `stealDeadlineAt` |
| S→C | `round:result` | `reveal: { list, outcome: PROVED \| STOLEN \| BUST, bid, answers: [{ player, saidBy? }] }` |

### 11.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `AUCTION` | `{ lists: [{ kind, title: { en, ar } } ×3] }` | Slots 0..2: every name of each list, most popular first |

The pipeline writes the titles in both languages: competitions are not catalog entities yet (07 §5.10), so titles cannot be built from catalog names at play time.

Generator (`kb bundle --auctions N`, 07 §5.8):
- **Source (N2):** built in Python from `core.goal` (no `derived` view yet). Transfermarkt goal events in usable matches (`core.usable_match`) of tier 1 and 2 competitions, from 2012 (its coverage). This is the first slice of D.3d goals (07 §5.10).
- **List kinds (N2):**
  - `SCORERS`: a club's scorers in one competition season;
  - `ASSISTERS`: its assist providers.
  - Own goals never count. An assist counts only when the assist provider is in the scoring team's lineup for that match; the rest are dropped and counted (the Söyüncü case, 07 §5.10).
  - Later kinds: scorers against a club, national-team tournament scorers, famous XIs, winners lists.
- **Kept when:**
  - 6 to 30 names (`--auction-min-answers`, `--auction-max-answers`);
  - **every name is a catalog entity** (DEC-69 stays at (a)), so any right name can be judged right;
  - at least 60% of names are known players (sitelinks ≥ 40, `--auction-known-share`);
  - no other kept list has the same names.
- **A lot:** 3 lists of close difficulty, from 3 different clubs or kinds; each list is in one lot only.
- **Difficulty:** from the share of known names and the list size.
- **Keys:**
  - a list: `auction:<kind>:<club qid>:<competition>:<season>`;
  - a lot: its three list keys.
- **Measured on 2026-11-19** (lists of 6–30 names, before the known-share filter):
  - tier 1: 1,671 scorer and 1,680 assister lists, of which 768 and 676 have every name in the catalog;
  - tier 2: 1,673 and 1,432, of which 420 and 352.
  - That is about 2,200 lists, or 730 lots.
  - **After every filter (built 2026-11-19):** 990 lists in 330 lots (difficulty 1: 153, 2: 78, 3: 44, 4: 55); the 60% known-players rule removes the most. Team names in titles are trimmed to how fans say them ("Croatia", "آرسنال", not "Croatia men's national football team").

### 11.5 Bot

- **Pick:** the list with the best expected count: answer count × its chance to know a name at that difficulty.
- **Bidding:** it raises by 1 while the current bid is below that expected count, with a small random push from its profile; otherwise it calls.
- **Proof and steal:** each name it sends is the most popular unsaid name of the list with its knowledge chance, otherwise a wrong name or silence, after `typingDelayMs`.

### 11.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` (most rounds), `targetScore` | 7, 3 | DEC-77 |
| `firstMover`, `firstMoverAfterRound1`, `rps.*` | `RPS`, `LOSER_STARTS` | §9.1, DEC-71 |
| `pickMs` | 10000 | DEC-77 |
| `bidding.turnMs`, `bidding.minOpeningBid` | 8000, 1 | DEC-76 (minimum), DEC-77 |
| `proof.ms`, `proof.maxWrong` | 45000, 3 | DEC-77 |
| `allIn.maxWrong` | 1 | DEC-77 |
| `steal.ms`, `steal.names` | 10000, 1 | DEC-76 (names), DEC-77 |
| `showWrongAnswers` | true | DEC-60 |
| `points.roundWin`, `points.allInWin` | 1, 2 | DEC-33 |

### 11.7 How it fits the engine

- **Rules:** pure `battles/domain/games/auction-rules.ts`; `AuctionRoundRunner` wraps them (§2.4), with `UsedAnswers` from §9.2.
- **Engine change (generic):** `targetScore` per game type, nullable. After each round the engine completes the battle when a score reaches it. No game-specific code.
- **Judging:** `AnswerChecker` with the picked list's slot as the accepted answers.
- **Actions:** `AUCTION_PICK`, `AUCTION_BID`, `AUCTION_CALL`, `AUCTION_ANSWER` (`is_correct`), `AUCTION_STEAL`, `TURN_TIMEOUT`. Question stats count a wrong `AUCTION_ANSWER` as a wrong answer.
- **One timer per phase:** each phase sets a single `phase` deadline timer; moving to the next phase cancels it and sets the next one, so a late timer can never act on the wrong phase.
- **Snapshot `currentRound`:**
  - `phase`, the 3 lists and the picked one;
  - the picker, the bids so far and whose turn;
  - the prover, the amount, the names found, the strikes;
  - the stealer, and the deadlines.

## 12. `VAULT` (الخزنة, N3)

Chosen by the product owner on 2026-11-17 (DEC-68; demo page: https://claude.ai/artifact/UemfyXeudLmbqPPw6gZ9ZD), and updated on 2026-11-25 to remove the single-digit cap. Each round is a vault with 4 numeric slots; each slot is the non-negative integer answer to a football question (single or multi-digit, such as shirt numbers 1–99, goals, shootouts, or titles). Both players race on the same vault at the same time. A try is all right or all wrong, with no per-slot feedback, so guessing does not pay. First to open 3 vaults wins.

### 12.1 A round

```mermaid
stateDiagram-v2
  [*] --> OPEN: round:start (4 questions)
  OPEN --> OPEN: a wrong try (that player is locked out), or a leak
  OPEN --> [*]: a right try (OPENED), or roundDeadlineAt (NOBODY)
```

1. **The vault:** a round's content is 4 questions (§12.4), shown to both players at once in `round:start`. Slot `i` holds the numeric answer to question `i`. Answers are kept as separate slots (not a flat concatenated string), so `[11, 2, 3, 10]` is never confused with `[1, 12, 3, 10]` and slot widths never leak whether an answer is one or two digits.
2. **No first mover:** both play at the same time (`firstMover: NONE`, §9.1).
3. **A try:** `vault:try { answers }` with one non-negative integer per question. The server compares the whole sequence in order.
   - Right: the round ends at once, won by that player (`OPENED`). Two right tries are ordered by arrival; the second is refused with `ROUND_CLOSED`.
   - Wrong: only the player who tried learns it (in the ack, §12.3), and nothing says which slot is wrong. That player is locked out for the next step of `lockoutMs` (`LockoutLadder`, §9.2: 3 s, 6 s, 9 s, then 9 s again); a try while locked is refused with `LOCKED_OUT` (the wrong try's ack and the snapshot carry `lockedUntil`).
4. **Leaks:** if nobody has opened the vault, one slot's whole answer is revealed to both players at `leaks.firstAtMs`, then another every `leaks.everyMs`, up to `leaks.max` (`HintSchedule`, §9.2). Which slot leaks is drawn from the unleaked ones with the seeded random source. A player who knows more answers opens after fewer leaks.
5. **Round end without an opener:** at `roundMs` the round ends with no winner (end reason `NO_WINNER`, reveal outcome `NOBODY`).
6. **Round points:** `points.vaultOpened` to the opener.
7. **End of the battle:** the first player whose score reaches `targetScore` (3) wins; `roundCount` is the most rounds (5, because a round can end with no winner). If the rounds run out first, scores decide as usual.
8. **Reveal:** at the end of every round, the full code (`number[]`) and each question's answer, so the players learn the facts they missed.
9. **Players:** 2 now; the rules do not depend on the count, so rooms (P8) can use them as they are.

### 12.2 Hidden information

- The opponent sees only how many tries you made (`vault:tried { participantId, tries }`), never the numbers you typed or when you are locked out (§9.3).
- The answers (and their digit counts) stay on the server until a leak or the reveal; `round:start` carries the question texts and `slotCount` only (named apart from LINEUP's `slots` list, so a client never reads one as the other).

### 12.3 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `vault:try { roundNo, answers }` | A try at all slots (`number[]`, one non-negative integer per question, up to 9999) |
| S→C | ack of `vault:try` | Only to the player: `{ accepted: true, data: { opened: false, lockedUntil, tries } }` on a wrong try (§2.4, private results in acks) |
| S→C | `round:start` | The questions in the viewer's language, `slotCount`, `roundDeadlineAt`, `firstLeakAt` |
| S→C | `vault:tried` | A player's try count after a wrong try (the tried numbers are never sent) |
| S→C | `vault:leak` | `position`, `answer`, `nextLeakAt` (null after the last) |
| S→C | `round:result` | `reveal: { code: number[], outcome: OPENED \| NOBODY, openedBy?, answers: [{ position, answer }] }` |

Refusals: `LOCKED_OUT`, `INVALID_CODE` (wrong slot count or out-of-range/non-integer number), `ROUND_CLOSED` (opened, or past the deadline).

### 12.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `VAULT` | `{ questions: [{ template, text: { en, ar }, answerNumber: 0..9999 } ×4] }` | None as entities: the code is the four `answerNumber`s, compared by the rules (like a `NUMBER` answer, §5.3) |

The pipeline writes each question in both languages from a hand-written template (EN and AR, like the `BUZZER` templates of 07 §5.8). Team, player and competition names come from the knowledge base; the stage and season are written by the template. The engine strips `answerNumber` before anything reaches a client.

Generator (`kb bundle --vaults N`, 07 §5.8), built from the N3 data slice (07 §5.10):

| Template | Question (EN) | Source | Kept when |
|---|---|---|---|
| `TEAM_GOALS` | How many goals did {team} score against {opponent} in the {stage} of the {competition} {season}? | `core.match` | tier-1 knockouts (round of 16 to final) and tier-2 finals; the leg is named in two-legged ties; goals after extra time, not the shootout |
| `FINAL_TOTAL_GOALS` | How many goals were scored in the {competition} {season} final, not counting the shootout? | `core.match` | finals; any non-negative total |
| `PLAYER_GOALS` | How many goals did {player} score against {opponent} in the {stage} of the {competition} {season}? | `core.goal` | 2 or more goals (a "1" is the obvious guess); the match's goal rows equal its score |
| `SHOOTOUT_SCORED` | How many penalties did {team} score in the shootout of the {stage} of the {competition} {season}? | `core.match` | the shootout score is known |
| `SHIRT_NUMBER` | Which shirt number did {player} wear for {team} in the {stage} of the {competition} {season}? | `core.lineup_slot` | a starter with number 1–99; finals and semi-finals first |
| `TITLES_SINCE_2000` | How many {competition} titles have {team} won since 2000? | `core.match` finals | only competitions with a usable final for every edition since 2000; teams that played at least one final (so 0 is a real answer) |

More templates (2026-12-01, `kb/vault_more.py`; the vault rule is unchanged: 4 facts of one difficulty from different groups, a template at most twice). Seasons come only from complete data (a league table needs every pair of clubs to have played; a player's season goals need every scorer of the edition linked; a tournament total needs the full schedule, 64 matches for a World Cup):

| Template | Question | Source |
|---|---|---|
| `PLAYER_SEASON_GOALS` | How many goals did {player} score in the {season} {competition}? | `core.goal`, 10+ goals, famous player |
| `TOURNAMENT_TOTAL_GOALS` / `TEAM_TOURNAMENT_GOALS` | How many goals were scored in the whole {season} {competition} / did {team} score at it? | World Cup and Euro with the full schedule |
| `BALLON_DOR_COUNT` / `EUROPEAN_CUP_TITLES` | How many Ballon d'Or awards did {player} win up to {year}? / titles had {team} won? | curated tables in `kb_overrides/` |
| `BIRTH_YEAR` | In which year was {player} born? | `core.entity` |

- **Every name is a catalog entity** and every player is a known player (sitelinks ≥ 40, `--vault-min-player-sitelinks`), so a fan can know the fact.
- **A vault:** 4 facts of the same difficulty, from 4 different matches (one fact never gives away another), with at most `--vault-max-per-template` (default 2) of the same template, so every vault mixes at least two kinds of question. Each fact is in one vault only. (A limit of 1 was measured first: it allowed only 152 vaults, because each difficulty needs 4 templates with facts left.)
- **Difficulty:** from the stage (a final is better known than a round of 16), the teams' and player's popularity, and the template.
- **Keys:** a fact `vault:<template>:<match id or team:competition>[:<player qid>]`; a vault, its four fact keys.
- **Measured on 2026-11-19 (dev, before the known-player and vault filters, under the original 0–9 cap):**
  - 793 usable knockout and final matches (541 tier-1 knockouts before the final, 252 finals; 169 `VERIFIED`), so up to 1,586 `TEAM_GOALS` and 252 `FINAL_TOTAL_GOALS` facts;
  - 758 of them have goal rows equal to the score: 236 `PLAYER_GOALS` facts (braces or more);
  - 79 shootouts: up to 158 `SHOOTOUT_SCORED` facts;
  - 570 of them have Transfermarkt lineups: 4,865 starters with a linked player and a number 1–9 (`SHIRT_NUMBER`); opening 1–99 adds two-digit shirt numbers (10, 11, 23, …) as well as 10+ goal and shootout totals;
  - `TITLES_SINCE_2000`: only the World Cup and the Euro have every final since 2000 today; AFCON (2025 final refused), Copa América and the Asian Cup miss one each until the curated finals arrive. Club title counts wait for the 2000–2011 curated finals.
  - That is about 2,000 facts outside `SHIRT_NUMBER`, enough for 400+ vaults with the one-per-template rule.
  - **After every filter (built 2026-11-20, before lifting the 0–9 cap on 2026-11-25):** 2,790 facts (`TEAM_GOALS` 1,582, `SHIRT_NUMBER` 579 after one fact per player, team and number, `FINAL_TOTAL_GOALS` 240, `PLAYER_GOALS` 218, `SHOOTOUT_SCORED` 156, `TITLES_SINCE_2000` 15), giving 545 vaults (difficulty 1: 25, 2: 137, 3: 122, 4: 224, 5: 37). The 2026 World Cup final (Spain 1–0 Argentina) comes from martj42 only and counts in the title totals.

### 12.5 Bot

- **Knowledge:** for each question it knows the answer with its chance at that difficulty (bot profile); leaked answers are known.
- **Trying:** when at most 1 slot is unknown to it (a runner constant, like the auction bot's decoy pool), it tries after `typingDelayMs`, guessing that slot without repeat from the plausible range of its question's template (`buildVaultBotGuesses`: 1–30 for `SHIRT_NUMBER`, 0–9 for the others), shuffled with the battle's seed. The range comes from the template a player reads too, never from the answer, so the bot learns nothing a human could not (ADR-0026); out of guesses it gives up, as a player would. It waits out its lockout like a player and looks again after each leak.
- It never reads the opponent's tries (it sees only the count, as a player does).

### 12.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` (most rounds), `targetScore` | 5, 3 | DEC-78 (first to 3: owner, 2026-11-17) |
| Slot count | one numeric answer per question: 4 from the generator | owner, 2026-11-17; multi-digit opened 2026-11-25 (content, not config) |
| `firstMover` | `NONE` | §9.1 |
| `lockoutMs` | `[3000, 6000, 9000]` | owner, 2026-11-17 |
| `leaks.firstAtMs`, `leaks.everyMs`, `leaks.max` | 45000, 15000, 3 | DEC-78 (45 s and 15 s: owner, 2026-11-17; the max is open) |
| `roundMs` | 120000 | DEC-78 |
| `latencyGraceMs` | 300 | §2.3 |
| `points.vaultOpened` | 1 | DEC-33 |

### 12.7 How it fits the engine

- **Rules:** pure `battles/domain/games/vault-rules.ts`; `VaultRoundRunner` wraps them (§2.4). The first users of `LockoutLadder` and `HintSchedule` (§9.2), written here.
- **Timers:** one `round` timer (`roundMs`) and one `leak` timer, rescheduled after each leak. Lockouts need no timer: a try is checked against `lockedUntil` with the clock passed in.
- **Judging:** exact element-by-element comparison of the submitted `answers` array with the four `answerNumber`s; no `AnswerChecker`, no catalog.
- **Actions:** `VAULT_TRY` (`is_correct`, the tried numbers joined with `-` as the answer text, never shown). Leaks are events only. Question stats count each wrong try as a wrong answer of the round.
- **Snapshot `currentRound`:** the questions, `slotCount`, the leaked `{ position, answer }` pairs, every player's try count, the viewer's own `lockedUntil`, `roundDeadlineAt`, `nextLeakAt`.

## 13. `HEX` (الهجمة, N4)

Chosen by the product owner on 2026-11-18 (DEC-68; demo page: https://claude.ai/artifact/5eXj3vULNojAzdhz3jwftc). A 5×5 board of hexagons with a letter in each cell. The player on turn picks a cell; both players get its question at once, and the first right answer **that starts with the cell's letter** takes the cell. One player connects west to east, the other north to south; the first to connect wins the board. A hex board cannot end in a draw once it is full.

### 13.1 A round (one board)

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (board, sides)
  PICKING --> RACING: a cell is picked (or pickDeadlineAt: a random open cell)
  RACING --> PICKING: a right answer takes the cell, or answerDeadlineAt (the cell stays open)
  RACING --> [*]: the taken cell connects its owner's two sides (CONNECTED)
  PICKING --> [*]: maxPicks reached (MAX_PICKS)
```

1. **The board:** `size × size` cells (5), rows offset like the demo, so each cell touches up to 6 others. Each cell shows one letter **in the viewer's language** (§13.2).
2. **Sides:** the round-1 rock-paper-scissors winner (§9.1) picks first and connects `WEST_EAST`; the other player connects `NORTH_SOUTH`.
3. **Pick:** the player on turn has `pickMs` to send `hex:pick { cell }` for an open cell; at the deadline the server picks a random open cell (`auto`).
4. **Race:** the cell's current question goes to both players at once, with `answerMs` to answer.
   - A right answer is a name from the question's list **and** the typed text starts with the cell's letter in that player's language. It takes the cell.
   - A name from the list typed with another first letter is refused with `WRONG_LETTER` (ack only, no lockout, DEC-79): it is a slip, not a wrong fact.
   - A wrong name locks that player out of this question for `lockoutMs` (`LockoutLadder`, §9.2, reset for each question). Others see that you are locked out, as in the demo.
   - Nobody right by `answerDeadlineAt`: the cell stays open and moves to its next question, so a later pick of it asks something new.
5. **Next pick:** the turn alternates after every race, whoever took the cell (DEC-79).
6. **"شيلها" (clear):** once per battle (`clear.usesPerBattle`), on your pick you may send `hex:pick { cell, clear: true }` for one of the opponent's cells. It becomes open with its next question, and that question is raced at once.
7. **Board end:** a taken cell that links its owner's two sides ends the board (`CONNECTED`, `points.boardWin`). If `maxPicks` picks pass first, the board ends with no winner (DEC-79; reveal outcome `MAX_PICKS`, round end reason `MAX_TURNS`), so a board of open cells nobody can answer does not run forever. `clearsLeft` is handed to the next board with the round's `carryOver`.
8. **Battle:** `roundCount` boards with `targetScore` (DEC-79: one board, about 4 minutes). With several boards, `firstMoverAfterRound1` decides who picks first and plays `WEST_EAST`.
9. **Reveal:** at the end of every race, up to 5 other right names for each viewer's letter (a name counts when one of its words starts with the letter; aliases are not loaded for this); at the end of the board, the winning path and the owners.
10. **Players:** exactly 2.

### 13.2 Letters in two languages

A typed answer is judged in the player's own language, and a letter belongs to one alphabet. So each cell carries a letter pair `{ ar, en }`, and every question of that cell has at least `minAnswersPerLetter` right names whose Arabic name or alias starts with the Arabic letter, and at least as many whose English name or alias starts with the English letter. Each player sees and must use their own language's letter. Two players with different languages race on the same question with different (never empty) answer sets; that is the price of mixed-language matchmaking, and it stays within one cell.

Letters are compared in matching form (07 §5.4, ADR-0021): `أ`, `إ` and `آ` are `ا`, case and accents do not count.

### 13.3 Hidden information

Nothing is secret between the players except the right answers (§7): the board, picks, lockouts and every right name are public. A wrong name is shown only with `showWrongAnswers` (DEC-60).

### 13.4 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `hex:pick { roundNo, cell, clear? }` | The player on turn picks an open cell, or clears an opponent cell |
| C→S | `hex:answer { roundNo, answer: { text } }` | A name during the race |
| S→C | `round:start` | The board (each cell's letter in the viewer's language), `sides`, `size`, the first picker, `pickDeadlineAt`, `clearsLeft` per player |
| S→C | `hex:turn` | Whose pick, `pickDeadlineAt` |
| S→C | `hex:race` | The picked cell, by whom, `auto`, `cleared`, the question title and the letter (viewer's language), `answerDeadlineAt` |
| S→C | `hex:answered` | A wrong name: who, `lockedUntil`, the name only with `showWrongAnswers` |
| S→C | `hex:claimed` | The cell, its new owner, the right name |
| S→C | `hex:expired` | Nobody answered: the cell stays open |
| S→C | `round:result` | `reveal: { outcome: CONNECTED \| MAX_PICKS \| FORFEIT, path?: cell[], owners: (participantId \| null)[] }` |

Refusals: `NOT_YOUR_PICK`, `CELL_TAKEN`, `CELL_NOT_OPPONENTS`, `NO_CLEARS_LEFT`, `NOT_RACING`, `LOCKED_OUT`, `WRONG_LETTER`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`.

### 13.5 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `HEX` | `{ size, cells: [{ letter: { en, ar }, questions: [{ kind, title: { en, ar } } × questionsPerCell] } × size²] }` | Slot `cell × questionsPerCell + question`: every name of that question's list |

The letter check is not in the accepted answers: the slot holds the whole list, and the rules check the typed text's first letter. So one stored list serves any letter.

Generator (`kb bundle --hexes N`, 07 §5.8):
- **Source (N4):** the AUCTION lists (§11.4: scorers and assisters per club and competition season, every name in the catalog, at least 60% known players). Later: any question whose answer is a name.
- **A board:** `size²` cells. Letter pairs are drawn from letters with enough lists in both languages; a letter repeats only when the board needs more cells than there are such letters (each at most `--hex-max-letter-repeats`, default 2). Each cell gets `--hex-questions-per-cell` (default 3) lists with at least `--hex-min-answers` (default 1) right names for both of its letters; a list appears once per board.
- **Difficulty:** from the known share of the right names for each cell's letters.
- **Keys:** a board, `hex:` plus a hash of its cell list keys and letters.
- **Built 2026-11-20:** `kb bundle --hexes 30` gives 30 boards (difficulty 2 mostly: the AUCTION lists are well known), each a list used at most once; the 60% known-players rule and the both-letters rule leave every common letter with dozens of lists. Board letters include `x` and `z` in English (Xavi, Xabi, Zidane), which pass the 20-list bar.
- **Measured on 2026-11-20 (dev):** 1,026 lists after the AUCTION filters. Arabic letters that start a name in at least 20 lists: 23 (`ا م ك د ج ف ب ر ل س ت ي ن خ غ ه و ش ع ز ص ح ث`; never `ط ق ض ظ ذ`), English: 22. About 8,500 list-and-letter questions per language. So a 25-cell board repeats two or three letters.

### 13.6 Bot

- **Pick:** the first open cell of its own shortest path (`findShortestPathFor`: a 0-1 breadth-first search where its cells cost 0, open cells 1 and the opponent's are blocked); it clears an opponent cell once, when that cell is on the opponent's shortest path and the opponent needs at most 2 more open cells (a runner constant). On a 3×3 board that is almost at once.
- **Race:** it knows a right name with its chance at the question's difficulty; it answers with a right name for its letter after `typingDelayMs`, otherwise it stays silent.

### 13.7 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `targetScore` | 1, 1 | DEC-79 |
| `firstMover`, `firstMoverAfterRound1`, `rps.*` | `RPS`, `ALTERNATE` | §9.1 |
| Board size | 5, from the content (the generator's `size`) | owner, 2026-11-18 (content, not config) |
| `pickMs`, `answerMs` | 5000, 15000 | owner, 2026-11-18 |
| `lockoutMs` | `[3000]` | owner, 2026-11-18 |
| `clear.usesPerBattle` | 1 | owner, 2026-11-18 |
| `maxPicks` | 60 | DEC-79 |
| `showWrongAnswers` | true | DEC-60 |
| `points.boardWin` | 1 | DEC-33 |

### 13.8 How it fits the engine

- **Rules:** pure `battles/domain/games/hex-rules.ts` with the board as data: cell owners, the adjacency of offset rows, and a breadth-first search for a connection. `HexRoundRunner` wraps them (§2.4), with `LockoutLadder` per question.
- **Judging:** `AnswerChecker` against the cell's current slot; the runner checks the first letter of the typed text (matching form) against the viewer's letter before the rules see it.
- **One timer per phase** (§11.7): the pick deadline, then the answer deadline.
- **Actions:** `HEX_PICK`, `HEX_CLEAR`, `HEX_ANSWER` (`is_correct`), `TURN_TIMEOUT`. Question stats count a wrong `HEX_ANSWER` as a wrong answer.
- **Snapshot `currentRound`:** the board (letters in the viewer's language, owners), `sides`, `phase`, whose pick, the racing cell with its question and letter, lockouts, clears left, `picks`, and the current deadline.

## 14. `LINEUP` (التشكيلة, N5)

Chosen by the product owner on 2026-11-17 (DEC-68; demo page: https://claude.ai/artifact/5YroowQ5Qt63dNXH3NHmjo). Each round shows one team's formation in a famous match ("Liverpool, 2019 Champions League final against Tottenham") with 11 empty slots. Both players type names at the same time; the server places each right name in its slot for whoever typed it first. Three names are shown beside the pitch, and one of them is a fake. Three rounds; the most points wins.

### 14.1 A round

```mermaid
stateDiagram-v2
  [*] --> OPEN: round:start (formation, 3 shown names)
  OPEN --> OPEN: a placed name, a wrong name (lockout), an accusation, the first-letter hints
  OPEN --> [*]: every typed slot taken, or roundDeadlineAt
```

1. **The formation:** a round's content is one team's starting XI in one match (§14.4). `round:start` shows the match (competition, season, stage, both teams, score), which team, and 11 slots, each with its line and role (GK, CB, LW, ... as codes the app translates) and the captain's armband on its slot. Names and shirt numbers stay hidden.
2. **No first mover:** both play at the same time (`firstMover: NONE`, §9.1).
3. **Three shown names:** two real starters (never the captain) and one fake: a player who sat on the bench in that match (§14.4). The three are shuffled and not placed in slots, so the board does not give the fake away.
4. **Typing a name:** `lineup:answer { text }`. The server judges it against the XI and the fake (§14.7) and answers in the ack:
   - **A starter in an empty slot:** placed for that player: `points.correct`, or `points.captain` for the captain's slot. Both players see it at once (`lineup:placed`).
   - **A starter already placed:** refused with `ALREADY_TAKEN`, no penalty (knowing it was not a mistake, being slower was).
   - **A shown name:** an accusation, at most `accuse.perPlayer` (1) per player per round. The fake: `points.accuseRight`, the fake is crossed out for both, and the two real shown names are placed in their slots with no owner. A real starter: `points.accuseWrong`.
   - **Anything else:** a wrong name. The player is locked out for the next step of `lockoutMs` (`LockoutLadder`, §9.2), which stops typing every famous player of the club. With `showWrongAnswers` (DEC-60) the opponent sees which player the text matched, never the text itself (ADR-0021).
   - The same wrong name again is refused `ALREADY_TRIED` with no new lockout (`UsedAnswers`, §9.2).
   - The fake, once found, is refused `ALREADY_TAKEN` like a placed starter.
5. **Hints:** at `hints.firstAtMs` (30 s), the first letter of every empty slot's player appears, in the viewer's language (`HintSchedule`, §9.2; `hints.max` 1 for now).
6. **Round end:** when every slot that can be typed is taken (the 9 not shown, or all 11 after the fake is found; end reason `LINEUP_COMPLETE`), or at `roundMs` (60 s, `TIME_UP`). The round's winner is the player with the most points in it (none on a tie); scores add up either way.
7. **Reveal:** the whole XI with shirt numbers, who placed each name, the fake and why it was fake ("on the bench that night"), and who unmasked it.
8. **End of the battle:** after `roundCount` (3) rounds the scores decide, ties as in DEC-33. There is no `targetScore`: points add up across rounds.
9. **Players:** 2 now. The rules do not depend on the count, so rooms (P8) can use them as they are.

### 14.2 Hidden information

- Which shown name is the fake stays on the server until someone unmasks it or the round ends (§9.3).
- A wrong accusation is public only as "X accused wrongly" (`lineup:accused { right: false }` without the name), so it does not tell the opponent which shown name is real.
- Names and shirt numbers of empty slots never leave the server before the reveal; hints carry only the first letter.
- Placed names, the player a wrong name matched (DEC-60) and scores are public; typed text never is.

### 14.3 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `lineup:answer { roundNo, text }` | A typed name: a slot, an accusation or a wrong name, decided by the server |
| S→C | ack of `lineup:answer` | Only to the player: `data: { result: PLACED \| WRONG \| ACCUSED_RIGHT \| ACCUSED_WRONG, slot?, lockedUntil }` (§2.4, private results in acks) |
| S→C | `round:start` | `title` (the match and the team, in the viewer's language), `matchLine`, `team` and `opponent` when the content has them (below), `slots: [{ slot, line, role, captain }]`, `shown: EntityRef[]`, `pointValues: { correct, captain, accuseRight, accuseWrong }` (from `points`, §14.6), `roundDeadlineAt`, `hintsAt` |
| S→C | `lineup:placed` | `slot`, `player`, `participantId` (null for the real shown names placed after an unmasking), `points` (this round's points per participant after the move) |
| S→C | `lineup:wrong` | `participantId`; `player` (whom the text matched) with `showWrongAnswers` |
| S→C | `lineup:accused` | `participantId`, `right`; `player` (the fake) only when right; `points` (this round's points per participant after the move) |
| S→C | `lineup:hint` | `letters: [{ slot, letter }]` in the viewer's language |
| S→C | `round:result` | `reveal: { title, matchLine?, team?, opponent?, pointValues, slots: [{ slot, line, role, captain, player, shirtNumber, placedBy }], fake: { player, reason: "BENCH", unmaskedBy } }` |

Refusals: `LOCKED_OUT`, `ALREADY_TAKEN`, `ACCUSATION_USED` (a shown name after the player's accusation is spent), `ALREADY_TRIED`, `EMPTY_ANSWER`, `ROUND_CLOSED`.

### 14.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `LINEUP` | `{ title: { en, ar }, matchLine?: { en, ar }, team?: LineupTeam, opponent?: LineupTeam, slots: [{ line, role, shirtNumber, captain, player } ×11], shown: [player ×3], fake: player }`, a `LineupTeam` being `{ names: { en, ar }, logoUrl: string \| null }` | Slot 0: the 11 starters; slot 1: the fake |

The slots are in drawing order (goalkeeper, then defenders, midfielders and forwards, each line left to right). The engine never sends `player` or `shirtNumber` of an empty slot, nor which shown name is `fake`. Lines are `GK`, `DEF`, `MID`, `FWD`; roles are codes (`GK`, `LB`, `CB`, `RB`, `DM`, `CM`, `AM`, `LM`, `RM`, `LW`, `RW`, `SS`, `CF`) that the app translates, or null when the source only knows the line (Fjelstul's `DF`, `MF`, `FW`). The title is text written by the pipeline (as for `AUCTION` and `VAULT`), because national teams are not catalog entities yet: "Liverpool against Tottenham Hotspur, final of the 2018-19 UEFA Champions League (2–0)".

**Both teams and their logos (2026-12-07, DEC-106).** The screen shows the two teams side by side, crest over name, with the team whose XI is written highlighted. So the content carries them apart from the title: `team` (whose lineup it is), `opponent`, and `matchLine` (stage, competition, season and score, without the teams: "2019 Champions League final (2–0)"). `logoUrl` is a club's logo or, for a national team, its country's flag, from Wikimedia Commons (07 §5.11); null when there is none, and the app then shows the team's short code on the disc. The engine sends each in the viewer's language (`team: { name, logoUrl }`). All three are optional: a bundle built before them still plays, and the app falls back to the title.

Generator (`kb bundle --lineups N`, 07 §5.8), from `core.lineup_slot` (07 §5.10, N5 slice):

- **Famous matches only** (DEC-67, the data plan: nobody remembers an ordinary league XI). Default (DEC-80): tier-1 knockouts from the round of 16 and tier-2 finals.
- **Every starter is a catalog player** with names in both languages, so every slot can be judged; at least `--lineup-min-known` (default 6) are known players (sitelinks ≥ 40).
- **The fake:** the best-known bench player of the same team in the same match (a known catalog player): the most believable starter who was not. A lineup with no such bench player is skipped.
- **The two real shown names:** drawn from the less known starters (never the captain, never the best-known player), so they help without giving away the stars.
- **Captain:** from the source; a lineup with no known captain is played without the armband (every slot `points.correct`).
- **Difficulty:** from the stage (final easiest to remember), the tier, the competition and the known share of the XI.
- **Keys:** `lineup:<competition>:<season>:<stage>[:leg<n>]:<home qid>-<away qid>:<team qid>`, stable across rebuilds (`core.match` ids are not). Both teams of one match are separate rounds; two legs of a tie are separate matches.
- **Measured on 2026-11-19 (dev, Transfermarkt lineups only, before the bench-player and known-player filters):** tier-1 lineups with all 11 starters in the catalog: finals 22, semi-finals 89, quarter-finals 148, round of 16 283 (542, almost all Champions League 2012–2026); tier-2 finals 228. Bench players in the catalog average 7–10 per tier-1 lineup, so a fake is almost always available. The World Cup comes from Fjelstul (220 knockout lineups 2002–2022 with 11 starters, before linking); the Euro has no lineup source yet.
- **Built 2026-11-20 (dev):** 760 rounds (Champions League 513, World Cup 62, super cups and cup finals the rest; finals 213, semi-finals 100, quarter-finals 162, rounds of 16 285), difficulty 1: 30, 2: 234, 3: 191, 4: 244, 5: 61; 693 with a known captain. The 2019 Champions League final comes out right (Henderson captain, Shaqiri the fake). World Cup knockouts lose most rounds to the catalog rule: 67 of 172 have all 11 starters in the catalog, because players of smaller nations are linked entities outside it (DEC-69).

### 14.5 Bot

- **Knowledge:** for each starter it knows the name with its chance at the round's difficulty, more for well-known players (bot profile, like the auction bot).
- **Typing:** it sends one known name every `typingDelayMs`, empty slots first, the captain first when it knows him; a wrong popular name now and then from its guess chance, and it waits out its lockout like a player.
- **Accusing:** only when it knows the fake (its chance at that difficulty), never a blind guess. It never reads the opponent's acks.

### 14.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `targetScore` | 3, null | owner, 2026-11-17 (3 rounds) |
| `firstMover` | `NONE` | §9.1 |
| `roundMs` | 60000 | owner, 2026-11-17 |
| `hints.firstAtMs`, `hints.everyMs`, `hints.max` | 30000, 0, 1 | owner, 2026-11-17 (30 s); DEC-80 (one wave) |
| `lockoutMs` | `[2000]` | DEC-80 |
| `accuse.perPlayer` | 1 | DEC-80 |
| `showWrongAnswers` | true | DEC-60 |
| `latencyGraceMs` | 300 | §2.3 |
| `points.correct`, `points.captain`, `points.accuseRight`, `points.accuseWrong` | 1, 2, 3, -2 | owner, 2026-11-17 |

### 14.7 How it fits the engine

- **Rules:** pure `battles/domain/games/lineup-rules.ts`: slot owners, the shown names, accusations per player, lockouts. `LineupRoundRunner` wraps them (§2.4), with `LockoutLadder`, `HintSchedule` and `UsedAnswers` from §9.2 (all three exist already).
- **Judging:** `AnswerChecker` against slot 0 (the XI); no match there, then slot 1 (the fake). The rules turn the matched entity into a placement (its slot from the content), an accusation (a shown entity) or a refusal. A typed name that matches a shown real starter is an accusation, not a placement.
- **Timers:** one `round` timer (`roundMs`) and one `hint` timer. Lockouts need no timer (checked against `lockedUntil` with the clock passed in, as in `VAULT`).
- **Actions:** `LINEUP_ANSWER` (`is_correct`, entity, typed text), `LINEUP_ACCUSE` (`is_correct`, points `accuseRight` or `accuseWrong`). Question stats count a wrong answer or a wrong accusation as wrong.
- **Bot (built):** it accuses the fake first when it knows it, then types the starters it knows (captain first), one per `typingDelayMs`; when it knows no more, it tries one popular wrong player with its guess chance, then stops.
- **Snapshot `currentRound`:** the header, the slots with their placed names and owners, the shown names (the fake crossed out once found), the hints out, the viewer's own `lockedUntil` and whether their accusation is spent, every player's score this round, `roundDeadlineAt`, `hintsAt`.

## 15. `ONE_TWO` (وان تو, N8)

Chosen by the product owner on 2026-11-20 (demo page: https://claude.ai/artifact/RvTPcYBeXDZQC946nVmvpX). A round is one rally between the two players, starting from a seed name. The player on the ball (the passer) picks the kind of link for the opponent; the opponent (the receiver) types a name that has that link with the ball, and that name becomes the next ball. Your answer is your opponent's question. A receiver who cannot return the pass loses the rally. The first to win `targetScore` (3) rallies wins.

Unlike every game so far, the answers are not stored per question: they come from a **link graph** between catalog entities (§15.4, ADR-0024), and the server judges each answer against the ball's neighbours of the picked link type. A rally is never a stored question, so content does not run out.

### 15.1 A round (one rally)

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (seed, passer) + oneTwo:offer
  PICKING --> ANSWERING: oneTwo:pass, or a random pass at pickDeadlineAt
  ANSWERING --> PICKING: a right, unused name (it becomes the ball; roles swap)
  ANSWERING --> [*]: a wrong, used or late answer (the passer wins the rally)
  PICKING --> [*]: dead end (no pass type has an answer) or maxPasses reached (no winner)
```

1. **Seed:** a round's content is one well-known catalog player (§15.4). `round:start` shows it and who passes first.
2. **Who passes first:** round 1, the rock-paper-scissors winner (`firstMover: RPS`, §9.1). From round 2, the loser of the previous rally (`nextPasser: LOSER`, DEC-81), as the `AUCTION` picker: passing first is the edge.
3. **The offer:** the server lists the pass types (§15.4) that fit the ball's kind (player or club) and have at least `minAnswers` (3) neighbours not yet named in this battle. It offers up to `offerCount` (3) of them, chosen at random, to both players (`oneTwo:offer`). The counts are never sent (DEC-81): the choice is about the opponent's knowledge, not about arithmetic.
4. **The pass:** `oneTwo:pass { passType }` within `pickMs` (10 s). A type outside the offer is refused `NOT_OFFERED`. At the deadline the server picks one of the offered types at random.
5. **The answer:** the receiver has `answerMs` (20 s) for one `oneTwo:answer { text }` (one try per pass, DEC-81). The server judges it against the neighbours of the ball for that pass type (§15.7):
   - **A right name not named before in this battle:** it becomes the ball, the receiver becomes the passer, and both players see the name with its evidence ("2014 Champions League final, Real Madrid 4–1 Atlético", `oneTwo:returned`). Then a new offer (step 3).
   - **A right name already named in this battle** (the seed counts): `BURNED`, the rally is lost (DEC-81).
   - **Anything else, or no answer by the deadline:** `WRONG` or `TIME_UP`, the rally is lost. With `showWrongAnswers` (DEC-60) the passer sees which entity the text matched, never the text itself (ADR-0021).
6. **Dead end:** if no pass type has `minAnswers` unused neighbours, the offer falls back to types with at least one. With none at all, the rally ends with no winner (`DEAD_END`) and the next round starts from a new seed (DEC-81). A rule that gave the point to anyone would make players hunt for names with no links.
7. **Long rallies:** after `maxPasses` (20) returns the rally ends with no winner (`MAX_PASSES`). This bounds a round; it should almost never happen.
8. **Reveal:** `round:result` carries the chain (each ball, the pass type, who returned it and the evidence), the failed answer, and up to 3 right answers that were not named, the best known first.
9. **End of the battle:** the first player to win `targetScore` (3) rallies. Rounds with no winner do not count, so the battle stops after `maxRounds` (7): the most rallies won wins, ties as in DEC-33.
10. **Names are burned for the whole battle,** not only the rally: `UsedAnswers` (§9.2) lives in the round's `carryOver`, so a name used in rally 1 is still burned in rally 3.
11. **Players:** 2 now. With more players (rooms, P8) the ball would go round the table; that is not designed yet.

### 15.2 Hidden information

- The neighbour lists and their sizes never leave the server; the offer carries pass types only.
- Typed text is never shown to the opponent (ADR-0021); a wrong answer shows only the entity it matched (DEC-60).
- Everything else is public: the ball, the offer, the chain and the scores. That is the game: both players see the ball and think about the same names.

### 15.3 Protocol (details in `api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `oneTwo:pass { roundNo, passType }` | The passer picks the link type for the receiver |
| C→S | `oneTwo:answer { roundNo, answer: { text } }` | The receiver's one try |
| S→C | ack of `oneTwo:answer` | Only to the receiver: `data: { result: RETURNED \| WRONG \| BURNED }` |
| S→C | `round:start` | `seed: EntityRef`, `passerId`; the first `oneTwo:offer` follows |
| S→C | `oneTwo:offer` | `ball: EntityRef`, `passerId`, `passTypes: PassType[]`, `pickDeadlineAt` |
| S→C | `oneTwo:passed` | `passType`, `receiverId`, `answerDeadlineAt`, `random: boolean` |
| S→C | `oneTwo:returned` | `entity`, `passType`, `evidence` (one string in the viewer's language), `participantId` (the new passer) |
| S→C | `oneTwo:missed` | `participantId`, `reason: WRONG \| BURNED \| TIME_UP`; `entity` (what the text matched) with `showWrongAnswers` |
| S→C | `round:result` | `reveal: { seed, chain: [{ entity, passType, returnedBy, evidence }], endReason: MISSED \| DEAD_END \| MAX_PASSES \| FORFEIT, missed: { participantId, reason, passType } \| null, examples: EntityRef[] }` |

Refusals: `NOT_YOUR_TURN` (a pass from the receiver, an answer from the passer, or a second answer to the same pass), `NOT_OFFERED`, `ALREADY_PASSED`, `PICK_WINDOW_CLOSED`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`.

### 15.4 Content and generator

**Pass types.** Five stored link types, read in one or both directions; each reading is a pass type the passer can pick:

| Link type (stored) | Between | Pass types (the question the receiver answers) |
|---|---|---|
| `FACED_IN_FINAL` | player – player, both starters on opposite sides of a final | `FACED_IN_FINAL`: "a player who faced him in a final" |
| `FACED_IN_KNOCKOUT` | player – player, both starters on opposite sides of a knockout match from the round of 16 | `FACED_IN_KNOCKOUT` |
| `SCORED_IN_SAME_MATCH` | player – player, both scored in one match (own goals do not count) | `SCORED_IN_SAME_MATCH` |
| `ASSISTED` | player → player, the assist provider → the scorer | `ASSIST_GIVEN`: "a player he set up"; `ASSIST_RECEIVED`: "a player who set him up" |
| `SCORED_AGAINST` | player → club | `SCORED_AGAINST`: "a club he scored against" (ball: player); `CONCEDED_TO`: "a player who scored against them" (ball: club) |

**Finals and trophies (product owner, 2026-12-07, DEC-81).** The offer kept reading as the same three questions, so five more link types, all from finals the knowledge base already has (starters, goals and the winner; a two-legged final or one without a winner is skipped):

| Link type (stored) | Between | Pass types |
|---|---|---|
| `WON_FINAL_TOGETHER` | player – player, both starters of the winning side of a final | `WON_FINAL_WITH`: "a player who won a final with him" |
| `BEAT_IN_FINAL` | player → player, a winning starter → a losing starter | `BEAT_IN_FINAL`: "a player he beat in a final" (ball: the winner); `LOST_FINAL_TO`: "a player who beat him in a final" (ball: the loser) |
| `CLUB_BEAT_IN_FINAL` | club → club, the winner → the loser | `BEAT_CLUB_IN_FINAL`; `LOST_FINAL_TO_CLUB` |
| `SCORED_FOR_IN_FINAL` | player → club he scored for in a final | `SCORED_FOR_IN_FINAL` (ball: player); `FINAL_SCORER_FOR` (ball: club) |
| `SCORED_AGAINST_IN_FINAL` | player → club he scored against in a final | `SCORED_AGAINST_IN_FINAL` (ball: player); `CONCEDED_IN_FINAL_TO` (ball: club) |

A player ball can now get ten pass types and a club ball five, so a club gets a full offer of three. The offer still holds `offerCount` (3) types drawn at random from those with enough neighbours, and the app words each question one way (2026-12-07: the second wording was dropped, plain Egyptian: "لاعب لعب ضد X في أي نهائي"). Next (not built): questions that carry a detail, such as "an Argentine forward who played here" (club ball, nationality and line from career spells); it needs the offer to carry each question's detail, a protocol change of its own. National teams are not catalog entities yet (DEC-69), so they are never a ball; World Cup and Euro matches still create links between players, and their evidence names the countries.

**Content.** A `ONE_TWO` question is a seed only; its accepted answers come from the graph, so `answers` is empty:

| `gameType` | Content | Accepted answers |
|---|---|---|
| `ONE_TWO` | `{ seed: entityRef }` | none stored: the link graph (`links.jsonl`) |

**Seeds** (`kb bundle --one-twos N`): well-known players (sitelinks ≥ 40) with at least 3 pass types that have 5 or more neighbours each, so the first offer is always full. Clubs are never seeds: a club ball has only `CONCEDED_TO`, so it cannot meet that bar. Difficulty from the seed's popularity and the size of its smallest offered list. DEC-44 keeps a player from getting the same seed twice; the rallies themselves are new every time.

**The graph** (`kb bundle --links`, 07 §5.10 N8 slice): every link whose two ends are catalog entities, from tier-1 and tier-2 competitions (DEC-67). Each link points at its evidence match: when two names are linked by several matches, the most memorable one is kept (a final, then the latest knockout round, then the latest match).

**Built 2026-11-20 (dev knowledge base, `kb bundle --one-twos`, full catalog):** 281,231 links (`FACED_IN_KNOCKOUT` 118,021, `SCORED_IN_SAME_MATCH` 56,653, `SCORED_AGAINST` 55,674, `ASSISTED` 32,909, `FACED_IN_FINAL` 17,974) and 33,677 evidence matches; fewer knockout links than measured below because knockout links count only from the round of 16 and a match whose teams have no names in both languages is never evidence. 1,079 seeds; difficulty from the seed's sitelinks (quintiles about 43, 47, 53 and 61), one step harder when its third pass type has fewer than 10 names. Check by hand: Godín and Modrić faced each other in the 2016 final (shootout), Modrić set up Ramos in the 2014 final, and a Champions League final beats a later Super Cup as evidence.

**Measured on 2026-11-20 (dev knowledge base, both ends in the catalog, tier 1–2):** `FACED_IN_KNOCKOUT` 199,930; `SCORED_IN_SAME_MATCH` 57,500; `SCORED_AGAINST` (clubs) 56,015; `ASSISTED` 33,517; `FACED_IN_FINAL` 17,974. Total 364,936 links, about 730,000 pass readings, about 32 per catalog player or club on average. Without the catalog and tier filters the same queries give 854,219. Plain "faced him in a match" (2.95 million pairs) is left out: almost any answer would do.

### 15.5 Bot

- **Passing:** it picks the offered type with the fewest unused answers (it is allowed to know the counts; players are not), with a chance of a random pick from its profile so it is not perfect.
- **Answering:** it knows an answer with its chance at the round's difficulty, more often when the ball is well known. When it knows one, it types the best-known unused neighbour after `typingDelayMs`; when it does not, it types a wrong popular name now and then, or lets the clock run out.
- It never reads the neighbour list in a way a player could not: its only advantage is the pass counts, as above.

### 15.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `targetScore`, `maxRounds` | 3, 7 | owner, 2026-11-20 (first to 3, the demo); DEC-81 (the cap) |
| `firstMover`, `nextPasser` | `RPS`, `LOSER` | owner, 2026-11-18 (rock-paper-scissors); DEC-81 |
| `pickMs`, `answerMs` | 10000, 20000 | owner, 2026-12-07 (doubled: 5 s and 10 s were too short); was 5000, 10000 (DEC-81) |
| `offerCount`, `minAnswers` | 3, 3 | owner, 2026-11-20 (3 offers); DEC-81 |
| `maxPasses` | 20 | DEC-81 |
| `passTypes` | the 16 of §15.4 | DEC-81 |
| `showWrongAnswers` | true | DEC-60 |
| `latencyGraceMs` | 300 | §2.3 |

### 15.7 How it fits the engine

- **Rules:** pure `battles/domain/games/one-two-rules.ts`: the ball, the passer, the phase (`PICKING` or `ANSWERING`), the offer, the chain and the rallies won. `OneTwoRoundRunner` wraps them (§2.4); `UsedAnswers` (§9.2) is carried across rounds in `carryOver` (§15.1 step 10).
- **Offer:** the runner asks question-bank for the number of neighbours per pass type of the ball, minus the ones already named (one indexed query, §15.8), and picks the offer with the battle's seeded random.
- **Judging:** a new `AnswerChecker.judgeTypedTextAgainstLinks(ballEntityId, passType, text, rules, usedEntityIds)`. It loads the ball's neighbours for that pass type with their search forms (one indexed query when the pass is made, kept by the runner until the answer), then follows §5.3 exactly as for a slot: closest accepted name with typo tolerance, and a text that is exactly another entity's name is wrong. Comparing against the neighbours only also settles most same-name cases: for a 2002 World Cup final ball only one Ronaldo is a neighbour.
- **Timers:** one phase timer at a time: `pick` (`pickMs`), then `answer` (`answerMs`).
- **Actions:** `ONE_TWO_PASS` (`is_correct` false when the server picked at the deadline), `ONE_TWO_ANSWER` (`is_correct`, entity, typed text; a timeout is an answer with no entity). Question stats count a wrong, burned or late answer as wrong for the seed question (`ANSWERING_ACTIONS`).
- **Built 2026-11-20:** `LinkGraphQuery` (question-bank) gives the unused link counts per pass type and a ball's neighbours with their evidence; `AnswerChecker.judgeTypedTextAgainstLinks` judges against those neighbours, with burned names losing ties. The runner loads the neighbours once per pass (also when the server picks at the deadline) and counts the next ball's links before the rules see a return. The bot passes the offered type with the fewest unused answers (a random one with its guess chance) and returns the best-known unused answer when it knows one.
- **Snapshot `currentRound`:** the seed, the chain with evidence, the ball, the passer, the phase, the offer or the picked pass type, the deadline, rallies won per player, and the names burned in this battle.

### 15.8 The link graph in the app (question-bank)

Question-bank owns the graph, as it owns the catalog (§5):

| Table | Columns | Key and indexes |
|---|---|---|
| `entity_links` | `from_entity_id`, `pass_type`, `to_entity_id`, `match_id` | primary key `(from_entity_id, pass_type, to_entity_id)` |
| `link_matches` | `id`, `external_key`, `evidence` (`{ en, ar }`) | `external_key` unique |
| `entity_link_counts` | `entity_id`, `pass_type`, `neighbour_count` | primary key `(entity_id, pass_type)` |

- Each link is stored once per pass-type reading, so every lookup starts from the ball: a symmetric link gives two rows of the same pass type, `ASSISTED` gives an `ASSIST_GIVEN` row and an `ASSIST_RECEIVED` row, `SCORED_AGAINST` a `SCORED_AGAINST` row and a `CONCEDED_TO` row. About 730,000 rows from the measured graph; the primary key finds a ball's neighbours for one pass type without reading the rest.
- `entity_link_counts` is filled at import, so an offer needs the counts plus "how many of the burned names are neighbours", one query on the same key.
- **Re-import:** the import batch keeps the graph's checksums next to the others, so the same bundle version with a rebuilt graph is refused as a reused version instead of being skipped as already imported.
- **A catalog without a graph:** the import drops the links that touch an entity the new catalog hides and counts again, so a name that left the catalog is never a legal or counted answer.
- The graph is a snapshot of the knowledge base, not a set of questions: importing a bundle that carries a graph replaces the whole graph in one transaction, under the content-change lock that question imports already take. A battle in progress keeps judging against the rows it read; a ball whose entity is gone from the new graph simply has no neighbours (`DEAD_END`).

## 16. `BRIDGE` (الكوبري, N9)

Chosen by the product owner on 2026-11-20 (demo page: https://claude.ai/artifact/MbWyGPfnbyKbCRUax1cdnX). Dots and boxes on a board of clubs. To draw the line between two neighbouring clubs, a player types someone who scored against both. A line that closes a square wins it and gives another turn; a wrong answer still draws the line, in grey, and a square it closes goes to the opponent. Most squares wins.

**Built 2026-11-21** (as below; changes from the design are folded in: `goalsSince` in `round:start`, `result` in `bridge:drawn`, the board size in the content, the end reason `BOARD_COMPLETE`).

### 16.1 A round (one board)

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (board) + bridge:turn
  PICKING --> ANSWERING: bridge:pick, or a random open line at pickDeadlineAt
  ANSWERING --> PICKING: a right answer that closes a square (same player) or any other result (next player)
  ANSWERING --> [*]: the last line is drawn
```

1. **The board:** `size × size` clubs (default 4 × 4: 24 lines, 9 squares, so no draw on squares). Every pair of neighbouring clubs has at least `minAnswersPerLine` (3) scorers in common (§16.4). Lines are numbered: horizontal ones row by row, then vertical ones.
2. **Who starts:** the rock-paper-scissors winner (`firstMover: RPS`, §9.1).
3. **The pick:** the player on turn picks an open line within `pickMs` (8 s): `bridge:pick { line }`. Both players see the two clubs (`bridge:question`). At the deadline the server picks a random open line, and the answer clock still runs.
4. **The answer:** one typed try within `answerMs` (12 s): `bridge:answer { text }`, judged against the players who scored against both clubs (§16.7).
   - **Right, and not used yet on this board:** the line is the player's, with the scorer's name on it. Every square it closes is theirs, and if it closed at least one, they play again.
   - **Anything else** (wrong, a scorer already used on this board, or no answer): the line is drawn grey. Every square it closes goes to the opponent (DEC-85). The turn passes.
5. **End:** when the last line is drawn. The most squares wins the round; equal squares (possible only on an even board) is a draw.
6. **Battle:** `roundCount` boards (default 1, about 4–5 minutes). Points are squares, so the battle score is the squares won.
7. **Players:** 2 now.

### 16.2 Hidden information

- The accepted scorers of every line stay on the server. After a right answer both players see the scorer and the two matches that make it true; after a grey line, nobody sees the answers until the reveal.
- The board, the picks and the owners are public. Typed text is never shown; a wrong answer shows only the entity it matched (DEC-60).

### 16.3 Protocol (`api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `bridge:pick { roundNo, line }` | The player on turn picks an open line |
| C→S | `bridge:answer { roundNo, answer: { text } }` | The one try for that line |
| S→C | ack of `bridge:answer` | Only to the sender: `data: { result: RIGHT \| WRONG \| USED }` |
| S→C | `round:start` | `size`, `clubs: EntityRef[size × size]` (row by row), `lines: [{ line, from, to }]`, `firstPickerId`, `goalsSince` (e.g. `2012-13`, from config) |
| S→C | `bridge:turn` | `participantId`, `pickDeadlineAt` |
| S→C | `bridge:question` | `line`, `clubs: [EntityRef, EntityRef]`, `auto`, `answerDeadlineAt` |
| S→C | `bridge:drawn` | `line`, `participantId`, `right`, `result: RIGHT \| WRONG \| USED \| TIME_UP`, `scorer?: EntityRef` and `evidence?: string[2]` (right only), `entity?` (what a wrong or used text matched), `squares: [{ square, ownerId }]` closed by this line, `scores` |
| S→C | `round:result` | `reveal: { lines: [{ line, drawnBy, right, scorer?, examples: EntityRef[] }], squares: (participantId \| null)[] }` |

Refusals: `NOT_YOUR_TURN`, `LINE_TAKEN`, `INVALID_LINE`, `PICK_WINDOW_CLOSED`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`.

**"Not in our records" (DEC-85):** the server sends no extra field. A `WRONG` line whose `entity` is set means the text named a known catalog player who is not linked to both clubs; the app words it as "not in our records (goals since `goalsSince`)", because the player may well have scored before our data starts. A `WRONG` line without `entity` named nobody.

### 16.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `BRIDGE` | `{ size, clubs: [entityRef × size²] }` (row by row) | none stored: the link graph (§16.7, ADR-0024) |

- **Answers come from the `ONE_TWO` link graph:** the scorers of a line are the `CONCEDED_TO` neighbours both clubs have in common. Nothing new is stored per board, and every right answer has its evidence matches.
- **Generator** (`kb bundle --bridges N`, 07 §5.10 N9 slice): boards of `--bridge-size` (default 4) well-known clubs per side (the `--bridge-clubs` most popular in the written catalog, default 60) placed so that every neighbouring pair has at least `--bridge-min-answers` (3) common scorers. Deterministic: attempt `n` is a shuffle seeded with `n`, then a repair search (swap the club on a short line with a spare club or another cell, always the swap that leaves the fewest short lines; give up when no swap helps or after 40 swaps); an attempt that cannot be repaired is skipped, so the first board kept is not always attempt 0, and boards with the same clubs in the same places are dropped. The same graph and clubs give the same boards.
- **Import checks:** a board is 3 to 5 clubs per side, `size²` different catalog clubs and no answer slots, and every line has at least one active player who scored against both clubs in the link graph as it stands after the import (a line nobody can answer would make every answer on it grey). The 3-scorer minimum is the generator's rule, not the importer's. A later graph import does not re-check boards it does not carry.
- **Difficulty:** from the hardest line: 15+ answers → 1, 10+ → 2, 6+ → 3, 4+ → 4, fewer → 5; one step harder when the median line has fewer than 15.
- **Built 2026-11-21:** 200 boards from the full graph (281,231 links) in 24 s, spread over difficulties 1–5 (40, 39, 55, 36, 30), using 53 of the 60 clubs.
- **Measured on 2026-11-20 (dev graph):** random 4 × 4 boards from the 60 most popular clubs already pass the 3-answer rule 71% of the time, with a median of 31 right answers per line and 7 on the hardest line (top 40: 59%, median 38; top 100: 39%, median 24). With 16 of 60 clubs in any order, the number of possible boards runs into the billions.
- **The data's era:** the graph holds goals of tier-1 and tier-2 club competitions since 2012-13 (Transfermarkt). A scorer from before that is true but not in our records, so the board says "goals since 2012-13" and the reveal says "not in our records" instead of "wrong" for a known player with no link (DEC-85).

### 16.5 Bot

- **Picking:** it takes the line that closes the most squares whenever one closes any; otherwise it avoids a third side of a square when it can; when every line gives one away, it picks the line that gives away the fewest squares.
- **Answering:** it knows an answer with its chance at the board's difficulty, plus 0.15 on a line with 20 or more scorers; when it knows one, it names the best-known unused scorer after `typingDelayMs`, otherwise a wrong popular player with `guessChance`, or nothing (the line then times out grey).
- **Picking** waits `typingDelayMs` too; among equally good lines it picks at random.

### 16.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `targetScore` | 1, null | DEC-85 |
| `size` | 4 | DEC-85: a generator flag (`--bridge-size`), not battle config: the board size comes with the content, as for `HEX` |
| `firstMover` | `RPS` | owner, 2026-11-18 |
| `firstMoverAfterRound1` | `LOSER_STARTS` | DEC-71: only with `roundCount` above 1 (one board by default). The loser of the last board picks first; after a drawn board (possible only on an even board) the shared first-mover rule passes it to the other seat |
| `pickMs`, `answerMs` | 8000, 12000 | DEC-85 (the demo: 12 s answers) |
| `wrongLine` | `GREY_GIVES_SQUARES` | owner, 2026-11-20 (the demo); `GREY_GIVES_NOTHING` is the other built option. DEC-85's "no line, turn lost" is not built (`TODO(DEC-85)`) |
| `goalsSince` | `2012-13` | DEC-85: the first season of the goals behind the answers, shown on the board |
| `showWrongAnswers` | true | DEC-60 |
| `points.square` | 1 | DEC-85 |

### 16.7 How it fits the engine

- **Rules:** pure `battles/domain/games/bridge-rules.ts`: lines and their owners (a participant or grey), squares and owners, the turn and its phase, scorers used on this board; extra turn after a closing right answer. `BridgeRoundRunner` wraps them (§2.4), with `UsedAnswers` (§9.2) for the board's scorers.
- **Judging:** `LinkGraphQuery.findCommonNeighbours(clubA, clubB, CONCEDED_TO)` loads a line's scorers once, when it is picked (one query on the primary key of `entity_links`, run for both clubs); then `AnswerChecker.judgeTypedTextAgainstLinks` judges against them, used scorers losing ties, exactly as `ONE_TWO` does.
- **Evidence:** the `link_matches` of the two `SCORED_AGAINST` rows of the scorer.
- **Timers:** one phase timer: `pick`, then `answer`.
- **Actions:** `BRIDGE_PICK` (`cell` = the line; `is_correct` false when the server picked), `BRIDGE_ANSWER` (`cell` = the line, `is_correct`; a timeout is an answer with no entity). `BRIDGE_ANSWER` is an answering action, so question stats count a wrong, used or late answer as wrong for the board.
- **End:** `BOARD_COMPLETE` when the last line is drawn, `FORFEIT` when a player leaves. A used scorer counting as wrong is the DEC-85 default; "refused, try again" is not built.
- **Snapshot `currentRound`:** the board, every line's owner (with scorer and evidence for right ones), square owners, the turn, its phase, the picked line and the deadline.

## 17. `THREAD` (الخيط, N7)

Chosen by the product owner on 2026-11-18 (demo page: https://claude.ai/artifact/S7aGkxim3RBeG3QwkE4ccD). One thread through five rooms. Both players race along the same thread at the same time. Each room's question points at the previous room's answer without naming it ("who set up that goal?"), so you cannot skip a link you do not know. First to the end of the thread wins it.

**Built 2026-11-21** (as below; changes from the design are folded in: rooms are 0-based on the wire, a `thread:jumped` event, the jump ack carries the answer slot, each room carries its own `answerKind`, the reveal shows each room's hop instead of a source match).

### 17.1 A round (one thread)

```mermaid
stateDiagram-v2
  [*] --> ROOM: round:start (room 1 for both)
  ROOM --> ROOM: right answer (next room) · wrong answer (lockout, same room) · jump right (two rooms on)
  ROOM --> [*]: someone answers the last room, or roundDeadlineAt
```

1. **The thread:** `roomCount` rooms (default 5). Room 1 names its subject in full ("the 2014 Champions League final"); every later room refers to the answer before it ("that player", "the club they beat"). Every room has exactly one right answer (§17.4).
2. **Start:** both players get room 1 at `round:start`; nobody moves first (`firstMover: NONE`).
3. **Answer:** typed text for your own current room, judged against that room's one answer (08 §5.3). **Right:** you move to the next room at once. **Wrong:** you are locked out of answering for the next step of `lockoutMs` (3, 6, 9 s; the last repeats), and you stay in the room. Tries are unlimited.
4. **Hint:** after `hint.afterMs` (20 s) on the same question, you get the first letter of its answer in your language. The hint belongs to the question on screen: one for the room, and one for the jump question, whose 20 s start when you jump and whose letter is the next room's. After a wrong jump answer the room's own question comes back with the room's own hint (due at once if its 20 s passed during the jump).
5. **The jump (القفزة):** once per thread (`jump.perThread`), instead of your current room you may ask for its jump question: one harder question that combines this room and the next ("who set up the first goal of the club they beat?"). Right: you skip both rooms. Wrong: the normal lockout, and the jump is spent. Not offered in the last room.
6. **End of a thread:** the first player to answer the last room wins it (`THREAD_COMPLETE`). At `roundDeadlineAt` (`roundMs`, default 150 s), the player in the higher room wins; the same room is a draw (DEC-86).
7. **Battle:** best of 3 threads (`roundCount` 3, `targetScore` 2), about 4 minutes. Points: `points.thread` per thread won.
8. **Players:** 2 now.

### 17.2 Hidden information

- You see only your own room's question. Of the opponent you see only their room number, their lockouts and whether they used the jump.
- Wrong answers are never shown to the opponent (`showWrongAnswers: false`): both players may be in the same room, and a wrong name would help the other rule it out (DEC-86).
- The answers stay on the server until the reveal, which shows the whole thread: each room's question, answer and the match it comes from.

### 17.3 Protocol (`api/WEBSOCKET.md`)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `thread:answer { roundNo, room, answer: { text } }` | An answer to your current room, 0-based (or to its jump question after `thread:jump`) |
| C→S | `thread:jump { roundNo, room }` | Swap your current room's question for its jump question |
| S→C | ack of `thread:answer` | Only to the sender: `data: { result: RIGHT \| WRONG, lockedUntil? }` |
| S→C | ack of `thread:jump` | Only to the sender: `data: { question, slot }` (the jump question; `slot` is the next room, whose answer it asks for) |
| S→C | `round:start` | `roomCount`, `room: { room: 0, question, jumping, hop, hintAt }`, `roundDeadlineAt`, `jumpsLeft` (the same room 0 for both) |
| S→C | `thread:progress` | `participantId`, `room` (`roomCount` when finished), `jumped`. To the mover it also carries `question`: their new room `{ room, question, jumping, hop, hintAt }`; the opponent gets the room number only |
| S→C | `thread:locked` | `participantId`, `lockedUntil`, and `entity` (what the text matched) only when `showWrongAnswers` is on; the typed text is never sent. The locked player also gets `question`: the question now on their screen (after a wrong jump answer, the room's own with its own hint) |
| S→C | `thread:jumped` | `participantId`, `room`: the opponent sees that the jump was used. The jumper also gets `question`: the jump question with its own `hintAt` and no letter |
| S→C | `thread:hint` | `participantId`, `room`; to that player also the `letter` |
| S→C | `round:result` | `reveal: { rooms: [{ room, hop, question, answer: EntityRef }], reached: { [participantId]: room } }` |

- Every room object carries `hop` (added 2026-12-01): the hop of the answer its question asks for, so while jumping it is the next room's. The app shows it as a badge ("أول جول"); it says what kind of link to look for, never the answer.
- One event goes to every player with data per viewer, so private parts (your question, your letter) ride on events everyone receives and the `seq` stays continuous.
- Refusals: `NOT_YOUR_ROOM`, `LOCKED_OUT`, `NO_JUMP_LEFT`, `JUMP_NOT_ALLOWED` (last room), `EMPTY_ANSWER`, `ROUND_CLOSED`.

### 17.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `THREAD` | `{ rooms: [{ hop, answerKind, text: LocalizedText, jumpText: LocalizedText \| null }] }` | slot `r` = exactly one entity of the room's `answerKind`: room `r`'s answer |

**Hops (v1, from the data we have today):** every hop goes from the previous answer to exactly one new answer.

| Hop | From → answer | Example (English) | One answer because |
|---|---|---|---|
| `FINAL_WINNER` | a named final → its winner | "Who won the 2014 Champions League final?" | room 1 only |
| `FINAL_OPPONENT` | a team in the current final → the other team | "Who did they beat in that final?" | two teams per match |
| `FIRST_SCORER` / `LAST_SCORER` | a team in the current match → its first or last scorer by minute | "Who scored their first goal that night?" | ordered by minute; own goals left out |
| `ASSIST` | the scorer of the current goal → who set it up | "Who set that goal up?" | one recorded assist |
| `CAPTAIN` | a team in the current match → its captain | "Who wore their armband that night?" | one captain per lineup |
| `SCORED_IN_FINAL_AGAINST` | a player → the team he scored against in a named final | "Which club did he score against in the 2018 Champions League final?" | one opponent per match |
| `NATIONALITY` | a player → his country | "Which country is he from?" | one citizenship; last room only (a dead end) |

- **Every hop names its match or stays in the current one.** No hop says "ever", "first" or "next" across seasons: our club goals and lineups start in 2012-13, and an all-time claim could be false outside our data (the DEC-85 lesson).
- **No "played for" hops** (the owner's rule: no career or teammate links).
- **A thread is valid when:** every room has exactly one answer given the room before it; the five answers are all different; every answer is a catalog entity with an English and an Arabic name; players are well known (`--thread-min-player-sitelinks`, default 30); no two rooms in a row use the same hop.
- **Jump text:** each hop has a question form and a noun-phrase form ("the club they beat in that final"); the jump question is room `r + 1`'s question with room `r`'s noun phrase as its subject. Written by the generator in both languages.
- **Difficulty:** from the least known answer of the thread.
- **Import checks:** 3 to 7 rooms with text in the same locales; a jump question in every room but the last; exactly one answer per room, all different, each a catalog entity of its room's `answerKind`. Judging a room uses that kind for the "exactly another entity's name" rule (08 §5.3).
- **Safety rules found while building:** a final with an own goal, a goal without a minute or a goal by an unlinked scorer has no scorer hops ("their first goal" would be unclear or wrong); two goals in the same minute have no first or last scorer; finals played over two legs are skipped; a final needs a winner (a shootout counts).
- **Built 2026-11-21 (full catalog):** 313 threads from 154 finals at `--threads-per-final 3`, difficulty 1–5: 89, 104, 75, 34, 11. Hops used: `SCORED_IN_FINAL_AGAINST` 289, `CAPTAIN` 249, `FIRST_SCORER` 215, `FINAL_OPPONENT` 165, `NATIONALITY` 148, `LAST_SCORER` 102, `ASSIST` 84. Super cups count as finals.
- **Coaches and venues:** the demo's "the coach of that team that night" needs coaches as catalog entities (Transfermarkt has 6,137 manager names as text, not linked yet) and stadiums as a new entity kind. They come as a later data slice with their own hops (DEC-86); v1 does without them.
- **Measured on 2026-11-21 (dev knowledge base):** 2,266 tier-1 and tier-2 knockout matches (252 finals), 6,361 goals in them (3,945 with an assist), 3,571 team lineups with a captain, 46,709 players with one citizenship. A prototype walk over the v1 hops from the finals alone finds **7,740 five-room threads from 193 of 248 finals** (median 24 per final) with answers of 30+ sitelinks, and 5,867 from 166 finals at 50+.
- **Variety:** threads of the same final share room 1, so the generator keeps at most `--threads-per-final` (default 3) per final, each different from room 2 on: about 580 threads from finals alone. Knockout rounds as room 1 ("the 2019 semi-final second leg") would multiply that, and are the first thing to add if the bank runs short.

### 17.5 Bot

- It knows each room's answer with its chance at the thread's difficulty and answers after `typingDelayMs`; when it does not, it sends a wrong popular name now and then (and serves the lockout) or waits for the hint, which raises its chance.
- It never jumps in v1 (`TODO(DEC-86)`).
- Built: one try per room after `typingDelayMs`, another when the hint comes out (+0.3 chance); a wrong popular name of the room's kind with `guessChance`.

### 17.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `targetScore` | 3, 2 | DEC-86 |
| `firstMover` | `NONE` | 08 §9.1: both race at once |
| `roundMs` | 150000 | DEC-86 |
| `lockoutMs` | [3000, 6000, 9000] | owner, 2026-11-18 (the demo) |
| `hint` | `{ afterMs: 20000 }` | owner, 2026-11-18 (the demo) |
| `jump.perThread` | 1 | owner, 2026-11-18 (the demo); a wrong jump spends it (DEC-86) |
| `timeUp` | `HIGHER_ROOM_WINS` | DEC-86 |
| `showWrongAnswers` | false | DEC-86 |
| `points.thread` | 1 | DEC-86 |

### 17.7 How it fits the engine

- **Rules:** pure `battles/domain/games/thread-rules.ts`: each participant's room, lockout (`LockoutLadder`, §9.2), hint due time (`HintSchedule`), jump state; the round ends at the last room or the deadline. `ThreadRoundRunner` wraps them (§2.4).
- **Judging:** the room's answer slot with `AnswerChecker.judgeTypedText` (08 §5.3), like any slot game; no link graph.
- **Timers:** one round deadline, one hint timer per participant.
- **Actions:** `THREAD_ANSWER` (`cell` = the answer slot, `is_correct`), `THREAD_JUMP` (`cell` = the room). `THREAD_ANSWER` is an answering action for question stats.
- **End:** `THREAD_COMPLETE`, `TIME_UP` or `FORFEIT` (no points on a forfeit).
- **Snapshot `currentRound`:** your room, its question (or its jump question), your lockout and hint, `jumpsLeft`, and the opponent's room.

## 18. `IMPOSTER` (المندس, P8b) and players per game type in rooms

Rules chosen by the product owner on 2026-11-21 (DEC-58): everyone but the imposter sees a footballer's name; players give one short clue each in turn, twice; then everyone votes for who they think the imposter is. If the imposter is caught, they get one last guess at the name. Rooms only (friends who joined with a code), no bots.

### 18.1 Players per game type in a room

`GAME_TYPE_PLAYER_COUNT` (03 §3.4 step 6) is config per game type: `players: { min, max }`, where `max` is capped by the room's `maxPlayers` (DEC-38: config, dev 8).

| Game types | Players | Why |
|---|---|---|
| `BUZZER`, `CAREER`, `WHO_IS_PLAYER` | 2 to `maxPlayers` | Reveal and buzz already plays with any number |
| `VAULT`, `THREAD` | 2 to `maxPlayers` (owner, 2026-11-21) | Races: everyone plays at once on the same content, so more players change nothing in the rules. First to open the vault, or to reach the end of the thread, wins; at time up the highest room wins, ties are a draw |
| `IMPOSTER` | 4 to `maxPlayers` (owner, 2026-11-21) | With 3, two clues give the imposter away too easily |
| `GRID`, `MINES`, `AUCTION`, `HEX`, `LINEUP`, `ONE_TWO`, `BRIDGE`, `SIEGE` | exactly 2 | Turn-based duels |
| `RADAR` | exactly 2 (rooms of 3+ are DEC-93 e) | Each player hides for the other |
| `FORGED` | exactly 2 (rooms of 3+ not designed) | Each player forges for the other (§26.1) |
| `EXCLUSIVE` | 3 to `maxPlayers`, rooms only (DEC-94 d) | With two players clashes are too rare |
| `WHO_HOLDS` | 3 to `maxPlayers`, rooms only, plays alone (DEC-97, ADR-0038) | One open round ended by the host; 3+ cards keep the table tense |

- **Leaving a race with 3 or more players:** the leaver is out of the round and the race goes on; the round ends on a forfeit only when one player is left (today's two-player rule is that case).

### 18.2 A round (one secret)

```mermaid
stateDiagram-v2
  [*] --> CLUES: round:start (the secret to all but the imposter)
  CLUES --> CLUES: each player gives one clue in turn, clueRounds times
  CLUES --> VOTING: the last clue, or its deadline
  VOTING --> GUESSING: the imposter has the most votes (caught)
  VOTING --> [*]: someone else has the most votes, or a tie (not caught)
  GUESSING --> [*]: the imposter's guess, or its deadline
```

1. **Roles:** one player is the imposter, chosen at random among those who have been imposter the fewest times in the battle, so nobody is imposter twice before everyone has been once, and never twice in a row (the last imposter is skipped when anyone else qualifies). The order and the past imposters are carried from round to round (`carryOver`). Everyone else sees the secret: a well-known footballer (`EntityRef`). The imposter sees only "you are the imposter".
2. **Clues:** `clueRounds` (2) rounds; in each, every player in a random order (the same order both rounds) gives one clue within `clueMs` (20 s): `imposter:clue { text }`, 1 to `maxClueLength` (40) characters. Everyone sees every clue with who gave it. A missed turn shows as "no clue".
3. **No player names in clues:** the server refuses a clue that names any catalog player (a full name or alternative name, or a distinctive name word such as "Messi"; the same matching as typed answers, 08 §5.3): `CLUE_NAMES_A_PLAYER`, and the player may try again within their time. It refuses every player name, not only the secret's, so a refusal tells the imposter nothing. Clubs, countries, positions and numbers are allowed ("Argentina", "number 10").
4. **Vote:** within `voteMs` (30 s) every player votes for one other player: `imposter:vote { participantId }`, changeable until the deadline. Who voted is shown at once, whom they voted for only at the reveal. A missing vote counts for nobody.
5. **Reveal:** the imposter is **caught** when they alone have the most votes; a tie at the top is not a catch (DEC-58).
6. **Last guess:** a caught imposter has `guessMs` (15 s) to type the secret: `imposter:guess { text }`, judged like any typed answer (typo tolerance, 08 §5.3). A right guess wins the round back.
7. **Points (owner's outline):** each player who voted for the imposter: `points.rightVote` (1), plus `points.onlyRightVote` (1) if they were the only one. The imposter: `points.perMissedVote` (1) for every other player who did not vote for them, plus `points.rightGuess` (2) for a right last guess. The round's winner is the imposter when not caught or after a right guess; otherwise nobody (the right voters still score).
8. **Battle:** one round per player (everyone is imposter once), at most `roundCount` (6); the engine picks the round count when the room starts, from the number of players (`oneRoundPerPlayer`). Most points wins; equal points share the place.

### 18.3 Hidden information

- The secret never reaches the imposter, before or during the round; the imposter's identity reaches nobody before the reveal; whom each player voted for stays hidden until the reveal.
- Clues are public: they are the game. Typed guesses are never shown, only whether the guess was right.
- **Moderation:** rooms are friends who share a code, and clues are 40 characters with no player names. Report and mute tools are needed before IMPOSTER is ever offered to strangers (it is not, and DEC-65 keeps matchmaking unfiltered).

### 18.4 Protocol (details in `api/WEBSOCKET.md` with the build)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `imposter:clue { roundNo, text }` | Your clue, on your turn |
| C→S | `imposter:vote { roundNo, participantId }` | Your vote (changeable until the deadline) |
| C→S | `imposter:guess { roundNo, answer: { text } }` | The caught imposter's last guess |
| S→C | `round:start` | `{ roundNo, gameType, order: participantId[], clueRounds, maxClueLength, secret?: EntityRef, isImposter }`: `secret` to everyone but the imposter, `isImposter: true` only to the imposter |
| S→C | `imposter:turn` | `{ participantId, clueRound, clueDeadlineAt }` |
| S→C | `imposter:clue` | `{ participantId, clueRound, text \| null }` (null: missed turn) |
| S→C | `imposter:vote-open` | `{ voteDeadlineAt }` |
| S→C | `imposter:voted` | `{ participantId }` (that they voted, not whom) |
| S→C | `imposter:revealed` | `{ imposterId, votes: { [voterId]: participantId \| null }, caught }`; when caught, `guessDeadlineAt` |
| S→C | `round:result` | `reveal: { secret: EntityRef, imposterId, votes, caught, guess: { right, entity? } \| null, clues: [{ participantId, clueRound, text \| null }] }` |

Refusals: `NOT_YOUR_TURN` (also a clue after its deadline), `CLUE_NAMES_A_PLAYER`, `CLUE_TOO_LONG`, `EMPTY_CLUE`, `VOTE_WINDOW_CLOSED`, `CANNOT_VOTE_FOR_YOURSELF`, `UNKNOWN_PARTICIPANT`, `NOT_THE_IMPOSTER`, `GUESS_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `PARTICIPANT_FORFEITED`.

### 18.5 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `IMPOSTER` | `{ secret: entityRef }` (a `PLAYER`) | slot 0 = `[secret]`, for the last guess |

- **Generator** (`kb bundle --imposters N`): the best-known catalog players (`--imposter-min-sitelinks`, default 60), spread over difficulties by sitelinks. A secret everyone at the table can describe is the point of the game.
- No round text: the clues are written by the players.

### 18.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `players` | `{ min: 4, max: 8 }` | owner, 2026-11-21 (max capped by `room.maxPlayers`) |
| `roundCount`, `oneRoundPerPlayer` | 6, true | DEC-58 (`roundCount` is the most rounds) |
| `clueRounds`, `clueMs`, `maxClueLength` | 2, 20000, 40 | owner, 2026-11-21 (clue turns); values DEC-58 |
| `voteMs`, `guessMs` | 30000, 15000 | DEC-58 |
| `tieIsCatch` | false | DEC-58 |
| `points` | `{ rightVote: 1, onlyRightVote: 1, perMissedVote: 1, rightGuess: 2 }` | owner's outline; values DEC-58 |

### 18.7 How it fits the engine

- **Rules:** pure `battles/domain/games/imposter-rules.ts`: the order, the clue turns, the votes, the catch, the last guess, points. `ImposterRoundRunner` wraps them (§2.4).
- **First mover:** `NONE` (the order is part of the round). **Bots:** none (rooms only, 03 §3.5).
- **Clue check:** a new `AnswerCatalogQuery.findPlayerNamedInText(text)` (question-bank): every one- to three-word run of the normalized clue against player search forms and distinctive name words. The words are read twice, with punctuation cut from their edges ("Messi.", «ميسي»، keep `alexander-arnold` whole) and split at every mark and between letters and digits ("Messi/Neymar", "Messi10"), so neither hides a name.
- **Room level:** ignored (`selection.followsRoomLevel: false`, default). Every secret is a famous player (60+ sitelinks, difficulty 1-2), because an honest player who does not know the secret cannot give a clue and looks like the imposter; the game is hard through the clues, not the secret. A MEDIUM or HARD room plays the same secrets instead of failing with `NOT_ENOUGH_CONTENT`. Revisit at playtesting (DEC-58).
- **Judging the guess:** slot 0 with `AnswerChecker.judgeTypedText`.
- **Actions:** `IMPOSTER_CLUE`, `IMPOSTER_VOTE`, `IMPOSTER_GUESS` (answering). Question stats count a caught imposter's wrong or missing guess as wrong.

### 18.8 As built (P8b, 2026-11-23)

- **Pieces:** `kb/imposters.py` and `kb bundle --imposters` (418 secrets at 60 sitelinks on the full catalog); `ImposterRules` (`battles/domain/games/imposter-rules.ts`, pure, with `pickNextImposter` and `shuffleClueOrder` taking the battle's seeded random); `ImposterRoundRunner`; `AnswerCatalogQuery.findPlayerNamedInText` (one SQL query: `search_forms && runs` on the GIN index, or a distinctive name word of a player); mobile data layer only (no screens).
- **Verdicts before rules:** the runner turns "does this clue name a player" and "is this guess the secret" into booleans, so the rules stay pure and time comes only from the injected clock. A refused clue costs no attempt: the turn stays until its deadline.
- **Votes:** stored as `IMPOSTER_VOTE` actions when the vote closes (`cell` = the clue-order position of whom they were for, `isCorrect` = it was the imposter), so a changed vote leaves no trace. The vote stays open until its deadline even when everyone voted (changeable until then).
- **Guess:** a missing or wrong guess is recorded as `IMPOSTER_GUESS` with `isCorrect: false` (question stats count it wrong); the reveal names the secret in `guess.entity` only after a right guess.
- **Matchmaking:** a game type whose `players.min` is above 2 is refused with `GAME_TYPE_UNAVAILABLE` (`isPlayableInMatchmaking`), also in the matcher tick.
- **Leaving (TODO(DEC-58)):** the imposter leaving ends the round with no winner and no points (`IMPOSTER_LEFT`); anyone else leaving is skipped in the clue order and loses their vote; one player left ends the round as a `FORFEIT` and the battle ends on the forfeit rule (03 §4.3).
- **Known trade-off:** a clue word that is also a distinctive surname (for example "best") is refused, because the check is the same name matching as typed answers; the player rephrases within their turn. Tune with `answers.singleWordMaxSharedBy`.
- **Not built:** report and mute tools for clues (needed before strangers; 08 §18.3), a bot, and screens.

## 19. Segments (الفقرات): one battle, several games (ADR-0025, DEC-59, DEC-87)

Owner, 2026-11-24: a random online match is made of segments that change from match to match; in a room the host picks the games and how many questions each gets. Leaderboard points come from random matches only (DEC-41).

### 19.1 The model

- A battle has `segments: [{ segmentNo, gameType, roundCount }]`, at least one. Rounds run in order; `roundNo` counts across the battle (1, 2, 3 … to the total), and every round knows its `segmentNo` and `gameType`.
- **Each segment plays as its game does today.** Its game config is snapshotted per segment (`battles.config.segments[].game`). First mover: a segment whose game uses rock-paper-scissors starts with a duel; `ALTERNATE` restarts inside each segment. `targetScore` ends the segment early. `oneRoundPerPlayer` (IMPOSTER) caps the segment's rounds at the member count, also when the host chose a larger count (`findSegmentRoundCount`).
- **Between segments:** `segment:end` (each player's raw points in the segment, places and place points), a pause of `engine.betweenSegmentsMs`, then `segment:start` for the next one.
- **Leaving:** a player who leaves is out of the rest of the battle, in every segment. Each game's own leaver rule applies inside the segment it happens in; a duel segment with one player left ends, and so does the battle (the one left wins, as today).
- **Seen questions and content** (DEC-44) are picked per segment, from that segment's game.

### 19.2 The result: place points (DEC-87)

- Raw points are not comparable across games, so each segment ranks its players by their raw points in it and gives **place points** from config (`segments.placePoints`, defaults below). Players tied in a segment share the higher place.
- The battle ranks players by total place points. Ties are broken by segments won, then by the raw points of the last segment; still tied is a draw (1v1) or a shared place (room).
- A one-segment battle gives exactly today's result.
- The leaderboard (random matches only) is unchanged: it reads the battle's outcome (`WIN` / `DRAW` / `LOSS`).
- **Recommended default (DEC-87 b):** 1v1: the segment winner gets 1, the loser 0, a tied segment 0 each, so a random match of 3 segments is "best of 3". Rooms of 3+: `placePoints` by place, first gets players − 1 down to 0 for last.

### 19.3 Random matchmaking

- **One queue** for everyone. `POST /v1/battles/matchmaking` takes no `gameType` any more.
- At match time the server draws `matchmaking.segments.count` segments (default 3) from `matchmaking.segments.pool` with the battle's seeded random, without repeating a game in one match (`allowRepeats: false`, config).
- The pool lists each game with its rounds in a random match: `[{ gameType, roundCount }]`. A pool entry's game must be enabled, played by 2 and have a bot; config validation refuses anything else at boot.
- A drawn game with no content left for these players (all seen, or none in their languages) is replaced by another draw from the pool; with no game left the join fails with `NO_CONTENT` (as today).
- The bot fallback (DEC-39) is unchanged; the bot plays every segment with that game's bot.
- **Recommended default pool (DEC-87 a):** BUZZER 3, CAREER 2, WHO_IS_PLAYER 2, GRID 1, MINES 1, AUCTION 1, HEX 1, LINEUP 1, VAULT 1, ONE_TWO 1, BRIDGE 1, THREAD 1, so a match lasts about 6 to 9 minutes. Tuned at playtesting.

### 19.4 Rooms

- The host sets `segments: [{ gameType, roundCount? }]` in `LOBBY` (replaces the room's single `gameType`). A missing `roundCount` is that game's official `roundCount`.
- Limits (config `rooms.segments`): 1 to `maxSegments` (default 5) segments; each `roundCount` from 1 to that game's `maxRoundsInRoom` (default 2 × its `roundCount`); the same game twice is allowed (`allowRepeats: true`).
- At start every segment must fit the member count (`players.min`/`max`, §18.1), or the start fails with `GAME_TYPE_PLAYER_COUNT` naming the segment. A segment whose game and filters cannot fill its rounds fails the start with `NOT_ENOUGH_CONTENT` naming the segment; nothing is played.
- The room's topics and level (§8) apply to every segment; a game with `followsRoomLevel: false` still ignores the level.
- A rematch replays the same segment list.

### 19.5 Storage, events and state

- `battles.config.segments` holds each segment's game config; `battles.game_type` keeps the game of a one-segment battle and becomes `NULL` for a multi-game one (migration: nullable). Each round row stores its `segment_no`. Question stats and seen questions are per question and do not change.
- **Events:** `segment:start { segmentNo, gameType, roundCount, firstRoundNo }`, `segment:end { segmentNo, results: [{ participantId, points, place, placePoints }] }`. `round:start` keeps `gameType` and adds `segmentNo`. `battle:found` and the snapshot carry the whole `segments` list (game types and round counts are public; content is not).
- **Play-state and history:** `segments` with each one's status and results; `BattleSummary.gameType` becomes `gameTypes: GameType[]`.
- **Mobile:** the round state already switches on each round's `gameType`; the session adds the segment list, the current segment and place points.

### 19.6 Not in this phase

Topic filters in random matchmaking (DEC-65), a player choosing games in random play, segment-specific leaderboards, screens.

### 19.7 As built (P8d, 2026-11-24)

- **Pieces:** `battles/domain/segments.ts` (pure: `shufflePoolForDraw`, `scoreSegment`, `placeParticipantsBySegments`); `LiveBattle` runs `config.segments` in order (`startSegment`, `endSegment`, a segment's own scores for `targetScore`); `BattleEngine.openBattle` picks content per segment, never the same question twice in one battle (`pickContentSkippingSeen(..., pickedAlready)`); `findSegmentListRefusal` in `domain/rooms/room-rules.ts`.
- **Place points:** `segments.pointsPerPlayerBeaten` (default 1): a player gets it for every player with fewer raw points in the segment. 1v1: the winner 1, a tie 0 each; a room's first gets players − 1. A one-segment battle keeps raw points as its score (exactly as before); a battle of several games scores place points.
- **Random queue:** `mm:queue:MIXED`; `matchmaking:join` and `POST /v1/battles/matchmaking` with no `gameType`. The draw never repeats a game (no `allowRepeats` option in matchmaking). A drawn game with no content left is skipped; none left at all fails with `NO_CONTENT`. Boot refuses a pool with a game twice, a disabled game, a game needing more than 2 players, or `count` above the pool size.
- **Single-game queues stay, behind `matchmaking.singleGameQueues`** (dev config: true): naming a game joins that game's queue. The e2e suite tests each game against a bot this way, and it helps playtesting one game. Production sets it false: naming a game is `GAME_TYPE_UNAVAILABLE`.
- **Rooms:** `segments` lives in `battle_rooms.config`; `battle_rooms.game_type` and the room view's `gameType` stay as the first segment's game (no migration, older clients keep working), and the view adds `segments` with real round counts. `PATCH {gameType}` makes a one-game list; `segments` wins when both come. Past the limits: `400 INVALID_SEGMENTS`. At start every segment's game must be on and fit the members (`GAME_TYPE_PLAYER_COUNT`, without naming the segment). Limits in `rooms.segments`: `maxSegments` 5, `maxRoundsMultiplier` 2, `allowRepeats` true.
- **Events and state:** `battle:found` keeps `gameType` (the first segment's) and adds `segments`; `segment:start` carries that segment's public `config`; `round:start` gets `segmentNo` from the engine for every game; the snapshot has `gameType` (current), `segmentNo`, `config` and `segments` with results. `BattleCompleted` (outbox) has `gameType` null for several games and a new `gameTypes` list; the points ledger accepts a null `gameType`.
- **Storage:** migration `20261124090000_battle_segments`: `battles.game_type` nullable, `battle_rounds.segment_no`.
- **Mobile:** `BattleSegment`, `SegmentStarted`, `SegmentEnded`, `BattleState.segments`, `currentSegmentNo`, `placePointsOf`; `joinMatchmaking()` with no game; `RoomSegment`, `updateRoom(segments:)`.
- **Not built:** `BattleSummary.gameTypes` (no battle history endpoint yet), a segment-specific leaderboard, screens.

## 20. `HIGH_PRESS` (الضغط العالي, N10)

Designed 2026-11-25 (demo page with a playable round: https://claude.ai/artifact/4DTQQBNizLVdeYa6owakZg). The first brief came from another agent; the product owner asked for a more competitive version, and this section is that version. **Backend built 2026-11-25 (§20.9 step 3), mobile data layer 2026-11-26 (step 4); screens next.**

Football poker on stacked constraints. Players take turns adding a constraint card ("played in the Bundesliga", "won the Champions League", "African") to a shared stack, and every card raises the pot. On their turn a player may instead call **«أثبت!»**: whoever added the last card must type one real footballer who fits every card on the stack. Right, they win the pot; wrong or late, the challenger wins it. A player who knows a fitting name may also **claim** the pot by naming it themselves. Bluffing is part of the game: a card only guarantees that *someone* in our data fits, not that its player knows who.

**What changed from the brief, and why:** card tiers are hidden, so knowledge reads the card instead of a label; the pot grows faster late (6, 10, 16, 24, 34), so a late bluff can turn a battle; a claim is allowed from depth 3 on any turn, so a player who knows more can attack instead of only defending; a name used in a proof or a claim is burned for the whole battle; teammate cards are dropped and honours added, with at most 2 club cards per stack (the owner asked for no more games on teammates and careers); and every ✓ in a proof shows its evidence from server facts. The brief's own example listed Huntelaar for Real Madrid + Premier League + Bundesliga, but he never played in England, which is why proof evidence comes from data only.

### 20.1 A round

```mermaid
stateDiagram-v2
  [*] --> TURN: round:start (base card, pot) + press:turn
  TURN --> TURN: press:stack (pot rises, the other player's turn)
  TURN --> PROVING: press:challenge (the last stacker proves) or press:claim (the caller proves)
  TURN --> [*]: the turn times out (the other player wins the pot)
  PROVING --> [*]: one typed name, judged against every card
```

1. **Start:** the round's content is one **base card** from a broad group (a club, a league, an honour) that at least `--press-min-base-pool` (40) eligible players fit, checked by the pipeline (§20.5). The pot opens at `pots[0]` (6) and the stack depth is 1 of `maxDepth` (5).
2. **Who starts:** rock-paper-scissors in round 1 (`firstMover: RPS`, §9.1), then the seats alternate (`firstMoverAfterRound1: ALTERNATE`).
3. **A turn** (`turnMs`, 12 s). The player on turn is dealt `cardsPerTurn` (3) cards (§20.2) and does one of:
   - **Stack** (`press:stack { cardId }`): one of the dealt cards joins the stack, the pot becomes `pots[depth]`, and the turn passes.
   - **Challenge** (`press:challenge`): only when the last card was added by the opponent (never against the base card). The last stacker becomes the prover.
   - **Claim** (`press:claim`): `claimsPerRound` (1) per player, and only from depth `claimMinDepth` (3), so the broad first cards are never a free pot. The caller becomes the prover; a wrong name gives the pot to the last stacker.
4. **Max pressure:** at `maxDepth`, or when no card can narrow the stack, nobody can stack. The player on turn must challenge or claim (a claim only if one is left).
5. **Proving** (`proveMs`, 15 s): one typed try, `press:prove { answer: { text } }`, judged by the catalog (§5.3). The name is right when it is an eligible player, fits every card on the stack (§20.4) and was not named earlier in this battle. Right: the prover wins the pot. Wrong, burned or late: the other player wins it.
6. **Burned names:** every player named in a proof or a claim, right or wrong, cannot be named again in this battle (`burnScope: BATTLE`), so round 3 needs deeper knowledge than round 1.
7. **Turn timeout:** the player on turn loses nerve: the other player wins the pot (`turnTimeout: OPPONENT_WINS_POT`), so nobody can stall.
8. **Battle:** `roundCount` rounds (default 3, about 1–2 minutes each). Points are pots, so the battle score is the sum of the pots won. In the random pool (§19) a segment plays 1 round.
9. **Players:** 2 now. Rooms of 3 or more (the turn passes around the circle) are DEC-89 (e), not built.

### 20.2 The card engine

- **Groups** (each card is one tag of one group; a stack is a set of tags):

| Group | Examples | On one stack | From (knowledge base) |
|---|---|---|---|
| `ORIGIN` | أفريقي, أمريكا الجنوبية, فرنسا, مصر | 1, or a continent then one of its countries | `core.player_country` |
| `POSITION` | حارس, دفاع, وسط, هجوم | 1 | the player's most frequent line in `core.lineup_slot`; a player with no lineup has no position and never fits one |
| `ERA` | مواليد قبل 1985, 1985–1990, بعد 1990 | 1 | birth year in `core.entity`; windows in the generator config (`data/config/press.toml`, DEC-89 (d)) |
| `CLUB` | لعب في ريال مدريد | up to `maxClubCards` (2) | `core.career_spell`, senior spells our lineups do not contradict: an undated spell needs a league lineup for the club, and a club whose lineups never show the player while other clubs' do (a loan) does not count; clubs with at least `min_club_players` (15) eligible players |
| `LEAGUE` | لعب في الدوري الإنجليزي | any | a spell at a club during a season the club was in that league, from league matches in `core.match` (2012-13 on). Before that, only a club in the league at both ends of our data counts (each of the first `stable_league_seasons` (3) seasons and the last one: Southampton, promoted in 2012, was in League One in 2010); after the last season, the last season counts; a league without matches (the Egyptian league today) has no card. Never the club's league today (`core.club_league`): Monza 2010–2013 was in Serie C |
| `HONOUR` | كسب دوري الأبطال, الدوري الأوروبي, كأس العالم, كأس الاتحاد الإنجليزي | any | finals in `core.match` with their lineups: in the winning team's final squad (DEC-89 (a)); the list is `honours` in `data/config/press.toml`. Euro and AFCON finals have no lineups yet, so they make no card until those lineups are loaded; the Ballon d'Or needs a hand-curated table and comes later |

- **No teammate group** ("played with Messi"): dropped at the owner's request.
- **A card is dealt only if it narrows the stack and keeps it provable:** with the stack plus the card, at least 1 eligible, not-yet-burned player fits, and fewer than fit now. A card that changes nothing (the Spanish league after Real Madrid) or empties the pool is never dealt. The server never claims that nobody in history fits.
- **Three hidden tiers:** the dealer picks one card where `wide` (`tiers.wideFrom`, 5+) players fit, one `tight` (`tiers.tightFrom` to `wideFrom − 1`, 2–4) and one `razor` (below `tightFrom`, exactly 1), then fills from the other tiers when one is empty. The tier is never sent or shown; the card order is shuffled. Bounds are config (`tiers`).
- **Deterministic:** dealing uses the battle's seeded random source, so a replay deals the same cards.
- **Eligible players:** active catalog players at or above `minPlayerSitelinks` (40). Only they make a card provable, and only they are named as examples. A less known player who fits still wins a proof, if our data has every fact.

### 20.3 Hidden information

- The dealt cards go only to the player on turn (`press:turn.cards`); the opponent sees only the card that was played.
- Pool sizes, tiers and fitting players stay on the server.
- After the round both players see the proof: the named player, a ✓ or ✗ per card with its evidence ("ريال مدريد 2007–2009", "مواليد 1984", "نهائي 2013"), and up to `revealExamples` (5) best-known eligible players who fitted and were not burned.
- A wrong name shows only the entity it matched (DEC-60). "Not in our records": a known player who fits in real life but misses a fact in our data is shown as not in our records, not as wrong (as DEC-85 does for `BRIDGE`).

### 20.4 Protocol (contract: `api/WEBSOCKET.md` §3, §4.3, §8c)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `press:stack { roundNo, cardId }` | The player on turn adds one of their dealt cards |
| C→S | `press:challenge { roundNo }` | The player on turn calls «أثبت!» on the last stacker |
| C→S | `press:claim { roundNo }` | The player on turn proves the stack themselves |
| C→S | `press:prove { roundNo, answer: { text } }` | The prover's one try |
| S→C | ack of `press:prove` | Only to the sender: `data: { result: RIGHT \| WRONG \| BURNED }` |
| S→C | `round:start` | `base: PressCard`, `pot`, `maxDepth`, `firstTurnParticipantId`, `claimsLeft: { [participantId]: number }` |
| S→C | `press:turn` | `participantId`, `depth`, `pot`, `canStack`, `canChallenge`, `canClaim`, `turnDeadlineAt`; `cards: PressCard[]` only in the copy of the player on turn |
| S→C | `press:stacked` | `participantId`, `card: PressCard`, `depth`, `pot` |
| S→C | `press:prove-started` | `proverId`, `kind: CHALLENGE \| CLAIM`, `callerId`, `pot`, `proveDeadlineAt` |
| S→C | `round:result` | `winnerParticipantIds`, `points`, `reveal: { outcome: PROVEN \| FAILED_PROOF \| TURN_TIMEOUT, proverId?, entity?: EntityRef, checks: [{ card, fits, evidence? }], examples: EntityRef[] }` |

`PressCard` is `{ cardId, group, label }`, the label in the viewer's language. The contract adds `pots`, `claimMinDepth` and `burned` to `round:start`, and to the reveal the `stack`, the `pot` and a `proof` with its `result` (`TIME_UP` for a late proof). Refusals: `NOT_YOUR_TURN`, `CARD_NOT_DEALT`, `STACK_FULL`, `NOTHING_TO_CHALLENGE`, `CLAIM_USED`, `CLAIM_TOO_EARLY`, `NOT_PROVER`, `PROVE_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`.

### 20.5 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `HIGH_PRESS` | `{ baseCardId }` | none stored: the player facts table (§20.6, ADR-0027) |

- **New bundle files** (07 §5.4): `press-cards.jsonl`, one card per line (`cardId`, `group`, `parentCardId` for a country's continent, labels in `ar` and `en`, optional `entityRef` of the club, league or competition); and `player-facts.jsonl`, one catalog player per line (`externalRef`, `eligible`, `cards: cardId[]`, `evidence: { cardId: { ar, en } }`). Only `eligible` players (sitelinks at or above `minPlayerSitelinks`) create cards, count for base cards and feed the dealer; the others carry the cards that exist, so naming a less known player who fits still wins a proof.
- **Generator** (`kb bundle --press-rounds N`, new `kb/press.py`): writes the cards, the facts of every catalog player (eligible at or above `--press-min-player-sitelinks`, 40), and `N` round lines, base cards with at least `minBasePool` eligible players spread over difficulties. The card rules (eras, honours, club and country minimums, the stable-seasons rule) are `data/config/press.toml` (`--press-config`), because the cards are bundle data, not server config. Honours come from finals with lineups in `core.match`: Champions League, Europa League, World Cup, Copa América, FA Cup, Copa del Rey, Coppa Italia and DFB-Pokal today (Transfermarkt since 2012-13, Fjelstul World Cups, the curated 2000–2011 Champions League finals when they land); Euro and AFCON are listed and wait for their final lineups.
- **Import checks:** every card of a fact is in `press-cards.jsonl`; at most one `ERA` and one `POSITION` card per player; a round's base card is a stored `CLUB`, `LEAGUE` or `HONOUR` card that at least one eligible player fits (how many is the pipeline's `--press-min-base-pool`, not an import check).
- **Measure before the backend:** the data step must report eligible players, cards per group, base cards with 40+ players, and the share of random 4-card stacks that stay provable. If too few stacks stay provable, widen the groups before writing engine code.

### 20.6 How it fits the engine

- **Rules:** pure `battles/domain/games/high-press-rules.ts` (`HighPressRules`): the stack, depth, pot, turn and phase, claims left, the prover and the result. The dealer is a pure function over bitsets in `high-press-deck.ts`: `dealPressCards(deck, stack, burned, random, rules)`, with `isCardAllowedOnStack` for the group rules.
- **Facts:** `question-bank` owns two tables, `press_cards` and `player_facts` (one row per player and card, with evidence and the `eligible` flag), replaced as a whole on import. `PlayerFactsQuery` (public entry) builds `PressFactsIndex` once per import: one `Uint32Array` mask per card over the eligible players, best known first (bit 0), and every player's cards with evidence. It checks the latest import id before each round (one small query) and rebuilds only when it changed, so the CLI's import reaches the API process without a restart.
- **Judging:** `PlayerFactsQuery.judgeTypedProof` lists every player who fits the stack (eligible or not) and judges the text against them with the usual typo tolerance (§5.3); a burned name loses ties and answers `BURNED`. `checkCardsOfPlayer` gives the ✓ or ✗ and evidence per card for the reveal.
- **Burned names:** carried from round to round (`carryOver`), or reset each round with `burnScope: ROUND`.
- **Timers:** one phase timer, the turn's or the proof's.
- **Actions:** `PRESS_STACK` (the card in `battle_round_actions.card_id`, migration `20261125130000_battle_action_card`), `PRESS_CHALLENGE`, `PRESS_CLAIM`, `PRESS_PROVE` (`is_correct`; a timeout is a prove with no entity), `TURN_TIMEOUT`.
- **End reasons:** `PROVEN`, `FAILED_PROOF`, `TURN_TIMEOUT`, `FORFEIT`.
- **Snapshot `currentRound`:** the stack with who added each card, depth, pots and pot, phase, turn and choices, claims left, burned names, the proof and its deadline, the round's points, and the dealt cards only in the copy of the player on turn.

### 20.7 Bot

- **Knowledge:** the eligible players are cut into five fame bands (best known first); the bot knows each player of band `b` with its profile's `knowsAnswerByDifficulty[b]`, drawn from the seed at the start of each round. Like every bot (ADR-0026, §12.5), it never reads the pool: it only intersects the stack with the players it knows.
- **On its turn:** it challenges when it knows nobody who fits the stack (with `challengeChance`); it claims when it knows a fitting name and the pot is at least `claimFromPot` (16); otherwise it stacks the tightest dealt card it can still prove, and with `bluffChance` (0.2) a card it cannot.
- **Proving:** it names the best-known fitting player it knows after `typingDelayMs`; otherwise the known player who fits most cards, which loses.

### 20.8 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` | 3 (1 in the random pool) | DEC-89 |
| `firstMover`, `firstMoverAfterRound1` | `RPS`, `ALTERNATE` | owner 2026-11-18 (RPS); DEC-71 |
| `pots` | `[6, 10, 16, 24, 34]` | DEC-89 (b) |
| `maxDepth`, `cardsPerTurn` | 5, 3 | DEC-89 |
| `turnMs`, `proveMs` | 12000, 15000 | DEC-89 |
| `claimsPerRound`, `claimMinDepth` | 1, 3 | DEC-89 (c) |
| `tiers.wideFrom`, `tiers.tightFrom` | 5, 2 (wide 5+, tight 2–4, razor 1) | DEC-89 |
| `maxClubCards` | 2 | DEC-89 (d); the era windows are generator config (`data/config/press.toml`), not battle config |
| `burnScope` | `BATTLE` (or `ROUND`) | DEC-89 |
| `turnTimeout` | `OPPONENT_WINS_POT` (or `NOBODY_WINS_POT`) | DEC-89 |
| `revealExamples`, `showWrongAnswers` | 5, true | DEC-60 |
| `bot.challengeChance`, `bot.claimFromPot`, `bot.bluffChance` | 0.8, 16, 0.2 | bot style; what it knows comes from the bot profile |

Eligibility (`--press-min-player-sitelinks`, 40) and the base pool (`--press-min-base-pool`, 40) are pipeline flags: the bundle already says who is eligible and which bases exist. `HIGH_PRESS` is not in the dev random pool yet (`matchmaking.segments.pool`), so the random queue does not play it until DEC-87 adds it; `singleGameQueues` and rooms do.

### 20.9 Build order (N10)

1. **Data** (`data/`): `kb/press.py`, the two bundle files, a dev bundle, and the measurement in §20.5. Stop and report the numbers.
2. **Contract:** `api/WEBSOCKET.md` (§20.4), 07 §5.4 (the two files), ADR-0027 accepted.
3. **Backend (built 2026-11-25):** the `question-bank` import and `PlayerFactsQuery`; the rules, dealer, runner and bot in `battles`; config; unit tests (dealer tiers, stacking rules, burn, claim depth, timeouts, bot) and an e2e battle against the bot. `dev-0016` imports: 300 cards, 55,082 facts of 6,462 players, 80 rounds.
4. **Mobile (built 2026-11-26):** the data layer as the `games/high_press/` module (events, a freezed round state, snapshot, actions; ADR-0028) and a `test_live` battle against the bot.
5. **Screens:** a `high-press` page in `design/preview` (the design agent prompt), reviewed before any Flutter UI.

Rough effort: data 1.5 days, backend 2.5 days, mobile 1 day.

## 21. `TIME_MACHINE` (آلة الزمن, N6)

Chosen by the product owner on 2026-11-17 (DEC-68; demo page: https://claude.ai/artifact/StfsEs492mtPr1Ljzk8h77). The game travels back in time, one year per turn, from the latest covered year. On each turn the opponent picks a tournament that had an edition that year (World Cup, Euro, AFCON or Champions League), and the server asks one fact about that edition. A wrong or late answer costs a heart. Each player has 3 hearts; the last player with a heart wins.

### 21.1 A round

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (year, hearts) + timeMachine:turn
  PICKING --> ANSWERING: timeMachine:pick, or a random pick at pickDeadlineAt
  ANSWERING --> PICKING: an answer or the deadline (next turn, one year back)
  ANSWERING --> [*]: a player's last heart
  PICKING --> [*]: maxTurns reached (more hearts wins; a tie is a draw)
```

1. **Content:** a round's content is a deck: one fact per tournament edition (§21.4). The deck never leaves the server; a turn reveals one fact.
2. **Who answers first:** the rock-paper-scissors winner answers first (`firstMover: RPS`, §9.1); the other player picks for them. Turns alternate.
3. **The year:** the first turn is the newest year with an edition in the deck. Every turn moves one year back. Past the oldest covered year the clock wraps to the newest year again, and facts already asked are skipped (DEC-84).
4. **The pick:** the picker sees the tournaments that have an edition in the deck for that year and picks one within `pickMs` (10 s): `timeMachine:pick { tournament }`. At the deadline the server picks one at random. Only tournaments with a fact left count; a year with none is skipped.
5. **"ارجعه للماضي" (send them back):** once per battle (`jumpBack.usesPerBattle`, 1), the picker may send this turn `jumpBack.years` (10) years further back: `timeMachine:pick { tournament, jumpBack: true }` picks from the editions of that older year. The clock then continues from the older year.
6. **The answer:** the answerer has `answerMs` (12 s) for one typed try (`timeMachine:answer { text }`), judged against the fact's accepted answers (§5.3). A right answer keeps the hearts; a wrong answer or no answer costs one heart. Either way, the answer and the fact are revealed to both (`timeMachine:answered`) and the next turn starts.
7. **End:** a player who loses their last heart loses the round (`LAST_HEART`). After `maxTurns` (40) the player with more hearts wins; equal hearts is a draw (`MAX_TURNS`).
8. **Battle:** `roundCount` rounds (default 1, about 3–5 minutes); the jump back is counted per battle, so it is carried in `carryOver`.
9. **Players:** 2 now.

### 21.2 Hidden information

- The deck stays on the server; only the asked fact's question, then its answers, are sent.
- The pick is public (it is part of the duel); typed text never is, and a wrong answer shows only the entity it matched (DEC-60).

### 21.3 Protocol (details in `api/WEBSOCKET.md` with the build)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `timeMachine:pick { roundNo, tournament, jumpBack? }` | The picker chooses the edition for the answerer |
| C→S | `timeMachine:answer { roundNo, answer: { text } }` | The answerer's one try |
| S→C | ack of `timeMachine:answer` | Only to the answerer: `data: { result: RIGHT \| WRONG }` |
| S→C | `round:start` | `hearts: [{ participantId, hearts }]`, `year`, `firstAnswererId` |
| S→C | `timeMachine:turn` | `year`, `answererId`, `pickerId`, `tournaments: string[]`, `jumpBackLeft`, `pickDeadlineAt` |
| S→C | `timeMachine:question` | `year`, `tournament`, `edition` (title in the viewer's language), `question`, `jumpedBack`, `answerDeadlineAt` |
| S→C | `timeMachine:answered` | `participantId`, `right`, `entity?` (what the text matched), `answers: EntityRef[]` (the right ones), `hearts` |
| S→C | `round:result` | `reveal: { endReason, turns: [{ year, tournament, question, answers, answeredBy, right }] }` |

Refusals: `NOT_YOUR_TURN`, `NOT_OFFERED` (a tournament with no edition left that year), `JUMP_BACK_USED`, `PICK_WINDOW_CLOSED`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`.

### 21.4 Content and generator

**Facts** (D.3e `edition_summary`, 07 §5.10 N6 slice), one template per kind, each with its accepted answers:

| Template | Question | Accepted answers | Needs |
|---|---|---|---|
| `WINNER` | "Who won the 2010 World Cup?" | the winner (a club, or a national team's country) | a usable final |
| `RUNNER_UP` | "Who lost the 2014 Champions League final?" | the loser | a usable final |
| `FINAL_SCORER` | "Name a scorer in the 2016 Euro final." | every scorer of the final (own goals not counted) | goals of the final that add up to the score |
| `TOP_SCORER` | "Who was the top scorer of the 2018 World Cup?" | every player tied on the most goals | goals of every match of the edition that add up to the scores |
| `KNOCKED_OUT` | "Who knocked Brazil out of the 2014 World Cup?" | the team that eliminated them | a usable knockout tie of a well-known team |

National teams answer as their **country** (the catalog's `COUNTRY` entities), so "Spain" is judged as Spain; national teams themselves stay out of the catalog (DEC-69). Only facts whose every accepted answer is a catalog entity are kept.

**A deck** (`gameType: TIME_MACHINE`): one fact per edition, chosen by the generator; decks differ in which fact each edition gets.

| `gameType` | Content | Accepted answers |
|---|---|---|
| `TIME_MACHINE` | `{ editions: [{ tournament, year, title: { en, ar }, template, question: { en, ar } }] }` | one slot per edition, in the same order |

`tournament` is a competition key (`world-cup`, `euro`, `africa-cup-of-nations`, `champions-league`); `year` is the year of the final. The engine picks the slot of the chosen edition.

**Coverage measured on 2026-11-20 (dev):** editions with a usable final since 2000: Champions League 13 (2013–2025), AFCON 13, World Cup 7, Euro 7 (Copa América 8 kept for later, DEC-84). Goals of the final today: Champions League 13, World Cup 5, Euro 5, AFCON 0. Fjelstul's World Cup goals (1,561 since 2002, 60% of scorers linked) and martj42's international goals are in `raw` and not yet in `core.goal`; loading them is part of the N6 slice. The Champions League 2000–2012 needs the curated finals file of D.3e. Without both, the clock runs 2013–2026 for the Champions League only, with international editions sprinkled in.

### 21.5 Bot

- **Picking:** it picks the tournament whose fact it guesses is hardest (the highest difficulty), and uses the jump back once when the answerer has more hearts than it does.
- **Answering:** it knows a fact with its chance at the fact's difficulty; when it knows it, it types the best-known accepted answer after `typingDelayMs`; otherwise a wrong popular entity of the same kind now and then, or nothing.

### 21.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `targetScore` | 1, null | DEC-84 |
| `firstMover` | `RPS` | owner, 2026-11-18 |
| `pickMs`, `answerMs` | 5000, 12000 | owner, 2026-11-17 (12 s); DEC-84 (5 s pick) |
| `hearts` | 3 | owner, 2026-11-17 |
| `jumpBack.usesPerBattle`, `jumpBack.years` | 1, 10 | owner, 2026-11-17 |
| `maxTurns` | 40 | DEC-84 |
| `tournaments` | `champions-league`, `world-cup`, `euro`, `africa-cup-of-nations` | owner, 2026-11-17 |
| `showWrongAnswers` | true | DEC-60 |

### 21.7 How it fits the engine

- **Rules:** pure `battles/domain/games/time-machine-rules.ts`: the year, the turn, the picker and answerer, hearts (`Hearts`, §9.2), the facts asked, the jump back. `TimeMachineRoundRunner` wraps them (§2.4).
- **Judging:** `AnswerChecker.judgeTypedText(contentId, slot, …)` on the chosen edition's slot, as every slot game does; the answer kind comes from the template (player, club or country).
- **Timers:** one phase timer: `pick`, then `answer`.
- **Actions:** `TIME_MACHINE_PICK` (`jumpBack`), `TIME_MACHINE_ANSWER` (`is_correct`; a timeout is an answer with no entity). Question stats count a wrong or late answer as wrong.

## 22. `RADAR` (الرادار, N12)

Chosen by the product owner on 2026-11-30 (demo page with a playable match against a bot: https://claude.ai/artifact/XUof9PMLVXBZNT6Mrtej6Z). Each player hides one footballer for the other, then both hunt at the same time. Every guess is a typed player name, and the server answers with a **reading**: six tiles that say how close the guess is to the hidden player on nationality, position, birth year and three honours. The first player to name their hidden player wins the round.

**Why it does not run out:** nothing is pre-written. The puzzle is the hidden player, picked by the opponent from a deal, and every reading is computed from player facts when the guess arrives (as `GRID` judges a cell). The eligible pool is 2,102 players today (`dev-0016`, §20); how many of them have a full profile is measured first (§22.4). Every round is a new puzzle and every hunt takes a different path.

**Not a career game:** there is no club tile, at the owner's request (no more games built on clubs and teammates). The tiles are origin, age and honours.

### 22.1 A round

```mermaid
stateDiagram-v2
  [*] --> HIDING: round:start (each player's own 3 cards)
  HIDING --> HUNTING: both hid, or hideDeadlineAt (the server hides a random card)
  HUNTING --> HUNTING: radar:guess → radar:read (full to the guesser, colours to the others)
  HUNTING --> [*]: a guess names the hidden player (FOUND)
  HUNTING --> [*]: both used every guess, or huntDeadlineAt (NOBODY_FOUND)
```

1. **Hiding** (`hideMs`, 10 s): each player gets `cardsPerDeal` (3) cards, each an eligible player (§22.4) with their six facts shown, and hides one with `radar:hide`. The two deals never share a player, and no player is dealt twice in a battle. A player who does not hide in time gets a random card of their deal hidden for them. Nobody moves first (`firstMover: NONE`).
2. **Hunting** (`huntMs`, 75 s): both players hunt at the same time for the player the *other* one hid. A guess is `radar:guess { answer: { text } }`, at most `maxGuesses` (8) per player and round.
3. **A guess** is judged against the catalog players that have all six facts (§22.4), with the usual typo tolerance (§5.3):
   - the hidden player → `FOUND`, the round ends;
   - another player with all six facts → a reading (§22.2), one guess spent;
   - a player we lack facts for → `NOT_IN_RECORDS`, no guess spent (as DEC-85 does for `BRIDGE`);
   - no player, or a player already guessed by this player this round → refused (`UNKNOWN_PLAYER`, `ALREADY_GUESSED`), no guess spent.
4. **The scout** («الكشّاف», `scoutsPerBattle` 1): during the hunt, `radar:scout` reveals one tile of your hidden player with its exact value, chosen at random among the tiles you have not yet hit. Only you see it.
5. **End:** the first `FOUND` wins the round. When every player has used `maxGuesses`, or at `huntDeadlineAt`, the round closes as `NOBODY_FOUND` and `noFindRule` decides (DEC-93 c): `MOST_HITS` (default) gives it to the player with more green tiles in their best reading, equal is a draw; `DRAW` always draws.
6. **Battle:** `roundCount` rounds (default 3). Points per round won: `points.roundWin` (1); the battle score is their sum. In the random pool (§19) a segment plays 1 round.
7. **Players:** exactly 2. Rooms of 3 or more (each player hides for the next one in a circle) are DEC-93 (e), not built.

### 22.2 The reading

Six tiles, in this order, each computed from the guessed player `g` and the hidden player `t`. The tile shows the **guessed** player's value, coloured by how close it is:

| Axis (`axis`) | `HIT` (green) | `NEAR` (amber) | `arrow` | Fact |
|---|---|---|---|---|
| `NATION` | same nation | same continent | — | nationality for sport (`P1532`, else `P27`) and its continent |
| `POSITION` | same line | the line next to it (GK ↔ DEF ↔ MID ↔ FWD) | — | the player's most frequent line in our lineups, as `HIGH_PRESS` (§20.2) |
| `BORN` | same year | within `near.bornYears` (2) | `UP` when `t` was born later, `DOWN` earlier | birth year |
| `UCL` | same number of Champions League titles | within `near.titles` (1) | `UP` / `DOWN` | in the winning team's squad of a final (§22.4) |
| `WORLD_CUP` | same status: `CHAMPION`, `PLAYED`, `NEVER` | — | — | World Cup squads and appearances (§22.4) |
| `BALLON_DOR` | same count | within `near.titles` (1) | `UP` / `DOWN` | a hand-curated table (§22.4) |

- The near ranges and the axes are config (`axes`, `near`), so a later version can swap `BALLON_DOR` for league titles (DEC-93 b) without changing the protocol.
- **What each side sees:** the guesser gets the guessed player, every tile's `state`, `arrow` and the guessed player's `value`. The other player gets only the guess number and each tile's `state` (`rivalReading: COLOURS`, DEC-93 a), never the name, the values or the arrows. With `rivalReading: COUNT` the other player sees only the guess count.

### 22.3 Protocol (contract: `api/WEBSOCKET.md` §3, §4.3, §8d)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `radar:hide { roundNo, card }` | During `HIDING`: hide card 0..2 of your own deal |
| C→S | `radar:guess { roundNo, answer: { text } }` | During `HUNTING`: one guess. The ack carries `data: { result: FOUND \| READ \| NOT_IN_RECORDS, guessesLeft }` only to the sender |
| C→S | `radar:scout { roundNo }` | During `HUNTING`, once per battle. The ack carries `data: { axis, value }` only to the sender |
| S→C | `round:start` | `cards: RadarCard[3]` (each viewer's own deal), `axes`, `maxGuesses`, `hideDeadlineAt`, `scoutsLeft` |
| S→C | `radar:hidden` | `participantId`: that player has hidden (never which card) |
| S→C | `radar:hunt` | Both hid: `huntDeadlineAt`, `hidden: RadarCard` (in each viewer's copy, the card they hid, so a resync can show it) |
| S→C | `radar:read` | `participantId`, `guessNo`, `tiles`; in the guesser's copy also `entity` and each tile's `arrow` and `value` |
| S→C | `round:result` | `reveal: { outcome: FOUND \| NOBODY_FOUND \| FORFEIT, finderId?, hidden: [{ hiderId, entity }], readings: [{ participantId, guesses: [{ entity, tiles }] }], bestHits }` |

`RadarCard` is `{ entity: EntityRef, facts: [{ axis, value }] }`; `value` is `{ label }` (nation, line, World Cup status, in the viewer's language) or `{ number }`. Refusals: `NOT_HIDING`, `INVALID_CARD`, `ALREADY_HID`, `NOT_HUNTING`, `NO_GUESSES_LEFT`, `UNKNOWN_PLAYER`, `ALREADY_GUESSED`, `EMPTY_ANSWER`, `NO_SCOUT_LEFT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET`.

### 22.4 Content and data

| `gameType` | Content | Accepted answers |
|---|---|---|
| `RADAR` | `{ pool: { topic: string \| null } }` | none stored: the radar profiles (below) |

- **Round lines** carry only the pool: `topic: null` deals from every eligible player; a topic (07 §5.9, for example `egypt` or `la-liga`) deals only players whose profile lists that topic, so room topic filters (P8c) work. The bundle writes one line per topic that has at least `minPoolPlayers` (60) eligible players. A report on a round goes to that line, and its reason names the reading.
- **Radar profiles** (new, `dev-0017`): each line of `player-facts.jsonl` gains `profile: { nation, continent, line, bornYear, uclTitles, worldCupStatus, ballonDor }`, any field null when unknown. A player is **radar-eligible** when `eligible` (as `HIGH_PRESS`, sitelinks at or above `minPlayerSitelinks`) and every field is known; only they are dealt. Any player with every field known may be **guessed**. A player whose six facts are identical to another player's is **never dealt** (on `dev-0017`, 475 of 1,743 eligible players, 27%): otherwise a guess could show six green tiles and still not be the hidden player. He can still be guessed.
- **Nation:** `P1532` (country for sport) first, else `P27`. A player with two countries on different continents or two placed countries (85 in `dev-0016`, France and Algeria for example) takes the national team he appears for in our World Cup squads or national-team lineups; still two, his profile's nation is null.
- **Line:** the most frequent line in our lineups (2012-13 on), as `HIGH_PRESS`; a player with no lineups takes Wikidata's position played (`P413`) mapped to a line.
- **Champions League titles** (measured 2026-11-30: counting only finals with lineups trusts **3** players, because those finals start in 2014). Three layers, in order:
  1. finals with lineups: in the winning team's squad (2013-14 on, the curated 2000–2012 finals when they land);
  2. older seasons: a curated winners table (`data/kb_overrides/ucl_winners.csv`, one row per final 1956–2013: year, winning club) crossed with the player's dated senior spells. A season counts when a spell at the winning club covers the whole season (it started before the final's year and ended after it). A spell that starts or ends in the final's year makes that season **uncertain**;
  3. **No external API** (product owner, 2026-11-30): API-Football is not a source of facts for the radar. An uncertain season stays uncertain until the curated table or a reviewed override (`data/kb_overrides/ucl_titles.csv`, one row per player and the count, `reviewed_by`) settles it.

  A player with an uncertain season left, or with no dated spells, gets **null**, never 0, so he is not radar-eligible. If too few players survive (the §22.4 measurement), the owner decides between a smaller pool, a hand-reviewed override for the best-known players, or swapping the `UCL` axis (DEC-93 b).
- **World Cup status:** `CHAMPION` in a winning squad, `PLAYED` in any finals squad, `NEVER` otherwise, from the Fjelstul squads 1930–2022 linked to Wikidata (the pre-2000 squads are linked in their own xref scope, so `tiers.toml` and the questions keep their 2000 start) and every World Cup lineup we hold. A player whose name and birth year match an unlinked squad member is null until the link is reviewed. Whether a squad member who never played counts as `PLAYED` is DEC-93 (d), default yes (squad).
- **Ballon d'Or:** a hand-curated table in `data/kb_overrides/ballon_dor.csv` (1956–2025 winners), reviewed by the product owner.
- **Measure before the backend:** the data step reports how many eligible players have a full profile, the share with a trusted UCL count, and the spread over continents, lines and decades. If fewer than 800 are radar-eligible, stop and decide with the owner.

### 22.5 How it fits the engine

- **Rules:** pure `battles/domain/games/radar-rules.ts` (`RadarRules`): the deals, hiding, guesses per player, the scout, the end and the winner. `readRadar(guessed, hidden, config)` is a pure function over two profiles; the bot and the tests use the same one.
- **Profiles:** `question-bank` stores them in a new table `player_profiles` (one row per player, replaced with `player_facts` on import, ADR-0027). `PlayerFactsQuery` gains `RadarProfilesIndex`: the radar-eligible players by topic, best known first, and every complete profile by entity id; rebuilt only when the import id changes, as `PressFactsIndex`.
- **Judging:** `PlayerFactsQuery.judgeRadarGuess(text)` matches the text against every player with a complete profile (§5.3 typo tolerance) and returns the entity or `NOT_IN_RECORDS` / `UNKNOWN_PLAYER`.
- **Dealing:** seeded from the battle's random source; one card per fame band (`deal.bands`, default top, middle, deep third of the pool) so each deal has an easy, a medium and a hard player; players dealt earlier in the battle are skipped (`carryOver`).
- **Timers:** one phase timer: hide, then hunt.
- **Actions:** `RADAR_HIDE`, `RADAR_GUESS` (`is_correct` for `FOUND`; a reading is not wrong), `RADAR_SCOUT`, `TURN_TIMEOUT` for a server-made hide.
- **End reasons:** `FOUND`, `NOBODY_FOUND`, `FORFEIT`.
- **Snapshot `currentRound`:** phase, deadlines, the viewer's own deal and hidden card, who has hidden, the viewer's own readings in full and the other player's readings as colours, guesses left, scouts left and the viewer's scout result.

### 22.6 Bot

- **Hiding:** picks one of its 3 cards at random, or the least known with `bot.hideHardestChance` (0.4).
- **Knowledge:** like `HIGH_PRESS` (§20.7): it knows each eligible player of fame band `b` with its profile's `knowsAnswerByDifficulty[b]`, drawn from the seed at the start of the round. It never reads the hidden player.
- **Hunting:** every `bot.guessEveryMs` (8–12 s) it guesses a known player whose readings would match every reading it has so far, with `bot.consistentChance` (0.72), otherwise any known player it has not guessed. When the human has used every guess, it speeds up to `bot.fastGuessMs` (1.2 s) so nobody waits.

### 22.7 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` | 3 (1 in the random pool) | DEC-93 |
| `firstMover` | `NONE` | both hide and hunt at the same time |
| `cardsPerDeal`, `deal.bands` | 3, `[0.1, 0.4]` (a star, a known player, any) | DEC-93 |
| `hideMs`, `huntMs` | 10000, 75000 | DEC-93 |
| `maxGuesses` | 8 | DEC-93 |
| `axes` | `[NATION, POSITION, BORN, UCL, WORLD_CUP, BALLON_DOR]` | DEC-93 (b) |
| `near.bornYears`, `near.titles` | 2, 1 | DEC-93 |
| `scoutsPerBattle` | 1 | DEC-93 |
| `rivalReading` | `COLOURS` (or `COUNT`) | DEC-93 (a) |
| `noFindRule` | `MOST_HITS` (or `DRAW`) | DEC-93 (c) |
| `points.roundWin` | 1 | DEC-93 |
| `minPoolPlayers` | 60 (pipeline flag `--radar-min-pool`) | pipeline |
| `bot.hideHardestChance`, `bot.consistentChance`, `bot.guessEveryMs`, `bot.fastGuessMs` | 0.4, 0.72, `[8000, 12000]`, 1200 | bot style |

`RADAR` is not in the dev random pool (`matchmaking.segments.pool`) until DEC-87 adds it; `singleGameQueues` and rooms of 2 play it.

### 22.8 Build order (N12)

1. **Design and contract** (this section, `api/WEBSOCKET.md` §8d, 07 §5.4, DEC-93, ADR-0034).
2. **Data** (Carbon session): the profile facts, the Ballon d'Or table, the curated Champions League winners table crossed with dated spells (no API-Football), the measurement in §22.4, then `dev-0017`. Stop and report the numbers.
3. **Backend** (orchestrator): `player_profiles` import and `RadarProfilesIndex`; rules, dealer, runner, bot; config; unit tests (every tile rule, near ranges, arrows, `NOT_IN_RECORDS`, repeats, the scout, both end rules, a hide timeout) and an e2e battle against the bot.
4. **Canvas** (orchestrator): artboards `RadarDeal`, `RadarHunt`, `RadarResult` and the radar world, on the `radar` page.
5. **Mobile** (Carbon session): the `games/radar/` module, its screens and a `test_live` battle against the bot.

## 23. `EXCLUSIVE` (انفرادة, N13)

Chosen by the product owner on 2026-11-30 (demo page with a playable room against three bots: https://claude.ai/artifact/WvK3jTjFDRjdiVvbZYFh9w). A game for a group of friends. Each round everyone gets the same list ("Ballon d'Or winners since 2000") and types three names in secret. A right name scores only if **nobody else in the room** wrote it. Then the names are revealed one by one in front of everyone.

**Why it does not run out:** the round is a list from our data (any list with `minAnswers` or more names, §23.4), and the score depends on who is in the room tonight. The same list plays differently with a different group.

**Not a rarity rule:** nothing here measures how famous a player is. "Exclusive" means only that nobody else in this room wrote the name (the owner rejected popularity rules in scoring).

### 23.1 A round

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start (the captain sees 3 lists with their answer counts)
  PICKING --> WRITING: exclusive:pick, or pickDeadlineAt (a random list)
  WRITING --> WRITING: exclusive:write / clear / read / lock (private to the writer)
  WRITING --> [*]: everyone locked, or writeDeadlineAt → round:result with the whole reveal
```

1. **Captain:** the room plays in a random order fixed at the start (seeded); round `r`'s captain is player `(r − 1) mod n`. The captain picks one of 3 lists, each shown with its title and answer count (`showAnswerCount`, DEC-94 c), in `pickMs` (10 s); at the deadline the server picks one at random. Everyone sees the list and its count.
2. **Writing** (`writeMs`, 25 s): everyone, the captain too, fills up to `slots` (3) slots in secret:
   - `exclusive:write { slot, answer: { text } }` sets or replaces a slot; `exclusive:clear { slot }` empties it;
   - `exclusive:read { targetId, answer: { text } }` («قريتك») puts a **read** in the last slot (`readSlot`): a guess at a name that `targetId` wrote. At most `readsPerRound` (1) per player, and only on another player still in the round;
   - `exclusive:lock` hands in early. Nobody sees anyone's entries, or whether they are right, before the reveal; the others see only how many slots each player filled and whether they locked.
3. **The reveal:** when everyone still in the round has locked, or at `writeDeadlineAt`, the server judges every entry against the list (§5.3 typo tolerance), then scores:

| Entry | Points (`points.*`) |
|---|---|
| A name in the list that nobody else wrote: **exclusive** | `exclusive` (+2) |
| A name in the list that someone else also wrote: **clash** (everyone who wrote it) | `clash` (0) |
| A name not in the list | `wrong` (−1) |
| A read: `targetId` wrote that name (in the list or not) | `readHit` (+3) to the reader; if it was the target's exclusive, the target loses it (`burned`: the exclusive's points come off) |
| A read that misses | `readMiss` (−1) |

   - Two spellings of the same player are the same name. A player's own repeated name counts once.
   - A read never makes a clash: it is a guess about a friend, not an entry in the list.
   - Empty slots score nothing.
4. **Order of the reveal:** the server sends the whole reveal at once in `round:result`, in the order the app plays it: the list's names that were written (clashes and exclusives shuffled), then wrong names, then reads, then up to `revealUnsaid` (8) names nobody wrote. The next round starts at `nextRoundAt`, which leaves `revealStepMs` (650 ms) per row plus `revealHoldMs` (4 s), so everyone watches the same reveal.
5. **Battle:** `roundCount` rounds (5), and at least one round per player so everyone is captain once (`oneRoundPerPlayer`, as `IMPOSTER`). Most points wins; equal points share the place. Scores may go below zero inside a battle; room battles earn no leaderboard points (DEC-41).
6. **Players:** 3 to `maxPlayers` (8), rooms only (DEC-94 d): with two players clashes are too rare for the game to work. No bots, as for every room game (03 §3.5).
7. **Leaving:** a player who leaves is out of the next rounds; their entries this round still count if they were in when the reveal ran; reads aimed at them miss without a penalty. Two players left ends the battle on the forfeit rule (03 §4.3).

### 23.2 Hidden information

- Entries and reads are private until the reveal: no event, ack or snapshot gives another player's text, matched entity, or whether it is right. A player's own entries come back to them only as the text they typed.
- `exclusive:progress` carries counts only: `filled` and `locked`.
- The reveal shows the matched entity for list names. A wrong entry shows the entity it matched only when `showWrongAnswers` is on (DEC-60), never the typed text.

### 23.3 Protocol (contract: `api/WEBSOCKET.md` §3, §4.3, §9b)

| Direction | Message | Purpose |
|---|---|---|
| C→S | `exclusive:pick { roundNo, list }` | The captain, during `PICKING`: list 0..2 |
| C→S | `exclusive:write { roundNo, slot, answer: { text } }` | During `WRITING`, not locked: set slot `slot` (0..`slots`−1). The ack echoes `data: { entries }`, the sender's own slots as typed |
| C→S | `exclusive:clear { roundNo, slot }` | During `WRITING`, not locked: empty a slot (a read too) |
| C→S | `exclusive:read { roundNo, targetId, answer: { text } }` | During `WRITING`, not locked: the read goes in `readSlot` |
| C→S | `exclusive:lock { roundNo }` | Hand in early; cannot be undone |
| S→C | `round:start` | `captainId`, `order`, `lists: [{ title, answerCount }×3]`, `pickDeadlineAt` |
| S→C | `exclusive:picked` | `list`, `title`, `answerCount`, `auto`, `slots`, `readSlot`, `writeDeadlineAt` |
| S→C | `exclusive:progress` | `participantId`, `filled`, `locked` |
| S→C | `round:result` | `reveal: { list, rows: [ExclusiveRow], unsaid: EntityRef[], nextRoundAt }`, `points` per participant |

`ExclusiveRow` is `{ kind: EXCLUSIVE \| CLASH \| BURNED \| WRONG \| READ_HIT \| READ_MISS, entity?: EntityRef, participantIds: string[], targetId?: string, points: { [participantId]: number } }`. `BURNED` is an exclusive that a read took away. Refusals: `NOT_CAPTAIN`, `INVALID_LIST`, `PICK_WINDOW_CLOSED`, `NOT_WRITING`, `INVALID_SLOT`, `SLOT_IS_READ`, `NO_READ_LEFT`, `INVALID_TARGET`, `LOCKED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET`.

### 23.4 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `EXCLUSIVE` | `{ lists: [{ kind, title } ×3] }`, the same shape as `AUCTION` (§11.4) | Slots 0..2: every name of each list |

- **Lists** with at least `--exclusive-min-answers` (8) and at most `--exclusive-max-answers` (30) names: the `AUCTION` list kinds (scorers and assisters per club and competition season, scorers against a club), plus three kinds from the new data: a national team's squad at a tournament (Fjelstul World Cup squads and the squads of our lineups), the winners of an honour in a period (Ballon d'Or table, finals squads), and, once coaches are in the knowledge base, the coaches who won a competition. No API-Football data (2026-11-30). The three lists of a line differ in kind and size, so the captain has a real choice.
- **Generator:** `kb bundle --exclusives N`, reusing the `AUCTION` list builders and the 60% known-players rule (§11.4). Written by the Carbon session with the `dev-0017` bundle.
- **Topics:** every list carries its topic tags (07 §5.9), so a room on `egypt` plays Egyptian lists.

### 23.5 How it fits the engine

- **Rules:** pure `battles/domain/games/exclusive-rules.ts` (`ExclusiveRules`): the captain order, the pick, each player's slots and read, locks, and `scoreExclusiveReveal(entries, reads, config)`, a pure function that returns the rows and points (the heart of the game, unit-tested with every case in §23.1 step 3).
- **Judging:** at the reveal only, `AnswerChecker.judgeTypedText(contentId, slot, text, rules)` on the picked list's slot for every entry and read; one call per distinct text.
- **Timers:** one phase timer: pick, write, then the reveal hold until `nextRoundAt`.
- **Actions:** `EXCLUSIVE_PICK`, `EXCLUSIVE_WRITE` (the final entries only, written at the reveal with `is_correct` and the entity), `EXCLUSIVE_READ` (`is_correct` = hit), `EXCLUSIVE_LOCK`. Question stats count each entry: a name in the list is right, a wrong name is wrong.
- **End reasons:** `REVEALED`, `FORFEIT`.
- **Snapshot `currentRound`:** phase, captain, the 3 lists (during `PICKING`) or the picked list, deadlines, each player's `filled` and `locked`, and the viewer's own entries as typed. During the reveal hold, the whole `round:result` reveal.

### 23.6 Configuration

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount`, `oneRoundPerPlayer` | 5, true | DEC-94 |
| `players` | `{ min: 3, max: maxPlayers }`, rooms only | DEC-94 (d) |
| `firstMover` | `NONE` (the captain order is part of the battle) | — |
| `pickMs`, `writeMs` | 10000, 25000 | DEC-94 |
| `slots`, `readSlot`, `readsPerRound` | 3, 2, 1 | DEC-94 (b) |
| `points` | `{ exclusive: 2, clash: 0, wrong: -1, readHit: 3, readMiss: -1 }` | DEC-94 (a) |
| `showAnswerCount` | true | DEC-94 (c) |
| `revealUnsaid`, `revealStepMs`, `revealHoldMs` | 8, 650, 4000 | DEC-94 |
| `showWrongAnswers` | true | DEC-60 |

### 23.7 Build order (N13)

1. **Design and contract** (this section, `api/WEBSOCKET.md` §9b, DEC-94).
2. **Data** (Carbon session, with `dev-0017`): `--exclusives N` and the three new list kinds.
3. **Backend** (orchestrator): rules, `scoreExclusiveReveal`, the runner, config; unit tests (every scoring case, reads on a clash, a read on a wrong name, leaving players, empty slots, the reveal order) and an e2e room of 3 sockets.
4. **Canvas** (orchestrator): artboards `ExclusivePick`, `ExclusiveWrite`, `ExclusiveReveal`, `ExclusiveEnd` and the stage world, on the `exclusive` page.
5. **Mobile** (Neon session): the `games/exclusive/` module, its screens and a `test_live` room of 3 test accounts.

## 24. `WHO_HOLDS` (مين معاه؟, N14)

An open-ended **rooms-only** social card game (ADR-0038). Before the match, every player receives two different conditions (for example «لعب في يوفنتوس» and «كسب الكرة الذهبية») and types a famous footballer who meets both. Once accepted, the owner chooses which **one** condition shows on their card; the other becomes a 7th face-down tile. When everyone is ready, the match runs on a server ticker: every `flipMs` (5 s) the server flips one face-down tile on one card for everyone. Anyone may tap a rival's card and type a name: right earns `points.rightGuess` (+3) and forces that card's owner to pick a new card while the room keeps playing; wrong locks the guesser's hand for `wrongLockMs` (4 s). A card that opens all 7 tiles and stays unnamed for `survivalGraceMs` (5 s) survives for `points.survived` (+2). The first player to reach `starAt` (15) earns a **star (★)** and every player's counter resets to 0. The room never ends by itself: the room host ends it.

### 24.1 Where it plays

- **Rooms only**, `players: { min: 3, max: 8 }` (DEC-97, `roomsOnly: true`). Never in matchmaking, never in the random segment pool, never in `singleGameQueues`, no bots (03 §3.5).
- **Plays alone** (`playsAlone: true`, ADR-0038): a room that picks `WHO_HOLDS` plays only that game. Room setup refuses any segment list of length > 1 that includes it (`GAME_PLAYS_ALONE`).
- **One open round** (`roundCount: 1`, `firstMover: NONE`): stays open until the room host ends it (`HOST_ENDED`), the safety cap `maxMatchMs` fires (`TIME_UP`), or active players drop below `players.min` (`TOO_FEW_PLAYERS`).
- **Content:** reuses a `RADAR` pool line via `contentGameType: "RADAR"`, filtered by the room's topic (P8c), with no new bundle files. Player pool = radar-eligible players of that topic (`RadarProfilesIndex`); conditions come from `PressFactsIndex` cards and the radar profiles (`dev-0017` or later; dev uses `dev-0018`).

### 24.2 State machine

```mermaid
stateDiagram-v2
  [*] --> PICKING: round:start + private whoHolds:conditions per seat
  PICKING --> PLAYING: every active seat READY (or pickDeadlineAt server picks) -> whoHolds:started
  PLAYING --> PLAYING: flip ticker (every flipMs), survival grace, guess right (+3, owner re-picks), wrong (lockout), star at starAt (counters -> 0)
  PICKING --> ENDED: whoHolds:end (host) | TOO_FEW_PLAYERS
  PLAYING --> ENDED: whoHolds:end (host) | maxMatchMs (TIME_UP) | TOO_FEW_PLAYERS
  ENDED --> [*]: round:result (reveals remaining cards, stars, stats, fastest catch)
```

Per-seat states:
- Before `PLAYING`: `PICKING` (typing a player) → `CHOOSING` (picking which condition to show, within `chooseMs`) → `READY` (card ready for the table).
- During `PLAYING`: `ON_TABLE` (card live on the table) → after card named or survived: `PICKING` (20 s re-pick while still allowed to guess rivals) → `CHOOSING` → `ON_TABLE`.

### 24.3 Conditions and card picking

- **Condition catalog:**
  - Press cards from `PressFactsIndex` matching `conditions.kinds` (default `["club", "league", "origin:country", "honour"]`; `era:*` and `pos:*` are off by default, DEC-97).
  - Honours computed from the radar profile: `honour:world-cup-champion` (`worldCupStatus = CHAMPION`), `honour:ucl-winner` (`uclTitles ≥ 1`), `honour:ballon-dor` (`ballonDor ≥ 1`), with localized labels in config `conditions.honourLabels`.
- **Drawing a pair** (seeded from the battle's random source): two conditions of **different kinds** with at least `conditions.minPlayersPerPair` (3) **free** pool players meeting both (free = not on the table now and not used as a card earlier in this battle), and no two seats holding the same pair at once. After `conditions.maxDrawTries` (200) tries, falls back to any pair with ≥ 1 free fitting player; if none exists, the server picks any free pool player directly (logging a warning with pool size only, never the player).
- **Broader condition:** the condition met by more pool players (tie: index `0`); used as the default shown condition on timeout.
- **Picking (`whoHolds:pick`):** the server resolves the typed text (typo tolerance as `judgeRadarGuess`) and checks in this exact order, returning the first failure:
  1. `PLAYER_NOT_FOUND` (matches no catalog player);
  2. `PLAYER_FACTS_INCOMPLETE` (known player missing any of the 6 radar facts);
  3. `PLAYER_TOO_OBSCURE` (complete facts, not `eligible`);
  4. `PLAYER_MISSES_CONDITION` (misses at least one condition; ack `data: { conditions: [0|1, …] }`);
  5. `PLAYER_TAKEN` (currently on the table or used earlier in this battle).
  Accepted: ack carries the owner's full card and `chooseDeadlineAt`.
- **Choosing shown condition (`whoHolds:show { condition: 0|1 }`):** within `chooseMs` (8 s); timeout shows the broader condition (`auto: true`).
- **Pre-match deadline:** `pickMs` (60 s). At `pickDeadlineAt` the server assigns a random free fitting player to every seat without an accepted card and shows the broader condition. The match starts as soon as every active seat is `READY`, or immediately after deadline server picks.
- **Re-pick during `PLAYING`:** after a player's card is named or survives, they get a new pair and `repickMs` (20 s) to type a player, then `chooseMs` to choose (timeouts auto-pick and show broader). They may keep guessing other cards while re-picking; others see their seat as `PICKING`.

### 24.4 The table, flips, guessing, survival and stars

- **Card & 7 tiles:** each card on the table has a battle-unique `cardNo`, owner, shown condition, and 7 tiles in fixed order: `NATION`, `POSITION`, `BORN`, `UCL`, `WORLD_CUP`, `BALLON_DOR`, `SECOND_CONDITION`. Tiles 0–5 use the exact `RADAR` localized values (§22.2); tile 6 is the hidden condition's label.
- **Flips:** every `flipMs` (5 s) the server picks uniformly among cards on the table with at least one face-down tile (cards whose owner is still picking/choosing are not on the table), then picks one of that card's face-down tiles uniformly, and emits `whoHolds:flip` with `nextFlipAt`. If no eligible card is on the table, the tick is a no-op and schedules the next tick.
- **Survival:** when a card's 7th tile flips open, a `survivalGraceMs` (5 s) timer starts for that card. If still unnamed when it fires, the owner scores `points.survived` (+2), `whoHolds:survived` reveals the card, and the owner re-picks.
- **Guessing (`whoHolds:guess { targetId, cardNo, answer }`):** any active player other than the card's owner, while not locked out. Checks: `OWN_CARD`, `CARD_NOT_ON_TABLE`, `CARD_CHANGED` (stale `cardNo`, no lockout), `HAND_LOCKED` (ack `data: { lockedUntil }`). Judged against all players with complete radar profiles:
  - Matches target card's player: ack `RIGHT`, `points.rightGuess` (+3), card revealed via `whoHolds:named` (including `openTiles`), owner re-picks.
  - Matches another known player: ack `WRONG`, guesser locked `wrongLockMs` (4 s) across **all** cards; room receives `whoHolds:missed { guesserId, participantId, cardNo }` without the text (`showWrongGuesses: false`, DEC-97).
  - Matches no player: ack `UNKNOWN_PLAYER`, no lockout, no broadcast.
  - Concurrent right guesses serialize through the battle's command queue: first wins, second gets `CARD_CHANGED` with no lockout.
- **Stars:** when any player's counter reaches `starAt` (15), they earn 1 star (`★`), **every** player's counter resets to 0 (`whoHolds:star`), and all cards on the table stay intact.
- **Leaving:** a leaver's card leaves the table and is revealed (`whoHolds:left`, no points). Dropping below `players.min` active players ends the battle (`TOO_FEW_PLAYERS`).
- **The end:** host sends `whoHolds:end` (`HOST_ENDED`; others get `NOT_ROOM_HOST`), or `maxMatchMs` (`TIME_UP`), or `TOO_FEW_PLAYERS`. `round:result` reveals remaining table cards and reports per-player stars, current counter, cards named, cards survived, and the room's fastest catch (fewest open tiles; ties: earliest). Battle score = **stars** (`placeParticipantsByScore`, equal stars share a place, DEC-33). Current counter is displayed only, never used for placements. Room leaderboard points follow the existing path (0, DEC-41).

### 24.5 Hidden information

- No event, ack, snapshot, or log line ever gives a non-owner a card's player, entity id, any face-down tile's value, or the hidden condition before its tile flips (or the card is named, survives, owner leaves, or the room ends).
- `whoHolds:conditions` is delivered **only** to the seat receiving the pair (per-participant `seq`, ADR-0038).
- `whoHolds:card` sends face-down tiles without values to everyone else, and full entity/values/hidden condition only to the card's owner.
- `whoHolds:missed` never carries typed text (`showWrongGuesses: false`).

### 24.6 How it fits the engine

- **Rules (pure domain):**
  - `battles/domain/games/who-holds-conditions.ts`: condition catalog from press cards and radar profiles, `findPlayersMeetingCondition`, `drawConditionPairForSeat`, `findBroaderCondition`.
  - `battles/domain/games/who-holds-pick.ts`: `judgeCardPick` enforcing the exact refusal order of §24.3.
  - `battles/domain/games/who-holds-table.ts`: cards, 7 tiles, `chooseNextFlip`, survival, lockouts, counters, stars, end summary and fastest catch.
  - `battles/domain/games/who-holds-rules.ts` (`WhoHoldsRules`): orchestrates state transitions and effects.
- **Runner:** `WhoHoldsRoundRunner` (`battles/application/rounds/who-holds-round-runner.ts`) loads `RadarProfilesIndex` and `PressFactsIndex`, manages timers (pick deadline, per-seat choose/re-pick deadlines, flip ticker, per-card survival grace, `maxMatchMs`), resolves `judgeRadarGuess`, checks `host.roomHostParticipantId()`, and emits per-viewer or owner-only events (`emitTo`, ADR-0038).
- **Actions:** `WHO_HOLDS_PICK`, `WHO_HOLDS_SHOW`, `WHO_HOLDS_GUESS` (`is_correct`, counted in question stats), `TURN_TIMEOUT` (server auto-picks). Question stats attach to the `RADAR` pool line as in `RADAR`.
- **End reasons:** `HOST_ENDED`, `TIME_UP`, `TOO_FEW_PLAYERS`.
- **Snapshot `currentRound`:** phase, `hostParticipantId`, deadlines (`pickDeadlineAt`, viewer's `chooseDeadlineAt`/`repickDeadlineAt`, `nextFlipAt`, viewer's `lockedUntil`, `endsAt`), seats with state/stars/counts, all table cards in public form, viewer's own card in full, and viewer's pending conditions when picking.

### 24.7 Configuration (`gameTypes.WHO_HOLDS`, all Pending in DEC-97)

| Key | Default (dev) | Decision |
|---|---|---|
| `enabled`, `roomsOnly`, `playsAlone`, `roundCount`, `firstMover` | `true`, `true`, `true`, `1`, `NONE` | ADR-0038 |
| `players` | `{ min: 3, max: 8 }` | DEC-97 |
| `contentGameType` | `"RADAR"` | ADR-0038 |
| `pickMs`, `chooseMs`, `repickMs` | `60000`, `8000`, `20000` | DEC-97 |
| `flipMs`, `survivalGraceMs`, `wrongLockMs`, `maxMatchMs` | `5000`, `5000`, `4000`, `1800000` | DEC-97 |
| `points` | `{ rightGuess: 3, survived: 2 }` | DEC-97 |
| `starAt` | `15` | DEC-97 |
| `showWrongGuesses` | `false` | DEC-97 |
| `conditions.kinds` | `["club", "league", "origin:country", "honour"]` | DEC-97 |
| `conditions.minPlayersPerPair`, `conditions.maxDrawTries` | `3`, `200` | DEC-97 |
| `conditions.honourLabels` | ar/en labels for World Cup champion, UCL winner, Ballon d'Or | DEC-97 |

### 24.8 Build order (N14)

1. **Artboards:** 14 `Meen*.dc.html` files in `design/preview/project/`.
2. **Design & contract:** this section, `WEBSOCKET.md` §3/§4/§9c, DEC-97, ADR-0038, ROADMAP N14, GLOSSARY.
3. **Backend domain:** conditions, pick judging, table/flips/stars/end, rules, unit tests (two configs) and hidden-information test.
4. **Backend application & wiring:** runner, engine hooks (ADR-0038), gateway commands, `playsAlone` room validation, Prisma enum migration, config, Testcontainers integration and e2e tests.
5. **REST contract:** OpenAPI snapshot + regenerated Dart API client.
6. **Mobile data layer:** `GameType.whoHolds`, freezed state, events, reducer, parsers, snapshot reader, actions, registry, `playsAlone` room setup, reducer tests.
7. **Mobile screens & live test:** `MeenWorld`, `MeenCard` (with 3D flip), `MeenIntro`, `MeenPick` (all states), `MeenPlay` (all states + star dialog), `MeenEnd`, goldens (ar/en), `test_live/who_holds_room_live_test.dart`, learn cards.

## 25. `SIEGE` (الحصار, N16)

Chosen and approved by the product owner on 2026-12-05 (playable demo: https://claude.ai/artifact/Nz98sTvP8gywa15uREf4nx, version 7). A 1v1 turn-based board game on a 5×5 board of clubs. Each cell carries one club and one question kind: «أبطال» (Champions League winner), «ذهبية» (Ballon d'Or winner), «مونديال» (World Cup winner), or «100+» (100+ league goals for that club). Both players start on opposite corners. On your turn you pick an open orthogonal neighbour and type a player who fits that cell's rule. Right: you move there and the cell you left closes in your colour. Wrong, already used in this battle, or time up: you stay and the target (or a random reachable cell on timeout) closes (burnt). Every turn closes **exact one cell**, so the board shrinks until a player starts a turn with no reachable cell and is trapped. No draw is possible.

### 25.1 Where it plays

- **Exactly 2 players** (as `GRID`, DEC-61): random matchmaking through its single-game queue (`singleGameQueues`), the Play tab's game card and GameSetup, and private rooms of exactly 2 (`players: { min: 2, max: 2 }`). Rooms with 3+ members cannot select `SIEGE` (`GAME_TYPE_PLAYER_COUNT`).
- **Not in the random segment pool by default** (`matchmaking.segments.pool` unchanged): a board takes about 5 minutes (Pending in DEC-100 b).
- **Bots:** yes, falls back to a bot in matchmaking like every 1v1 game (§3.3).
- **Who starts:** rock-paper-scissors (`firstMover: "RPS"`, §9.1). The winner moves first.
- **Battle length:** `roundCount` boards (default `1`, `targetScore: 1`, DEC-100 a); with several boards, `firstMoverAfterRound1: "ALTERNATE"`.

### 25.2 A round (one board)

```mermaid
stateDiagram-v2
  [*] --> PLAYING: round:start (board, positions, firstMoverId) + siege:turn
  PLAYING --> PLAYING: siege:move RIGHT (move, close cell left, mark used, next turn)
  PLAYING --> PLAYING: siege:move WRONG | PLAYER_ALREADY_USED (stay, burn target cell, next turn)
  PLAYING --> PLAYING: turnDeadlineAt TIMEOUT (stay, burn seeded random reachable cell, next turn)
  PLAYING --> [*]: next player has 0 reachable cells (TRAPPED)
  PLAYING --> [*]: safety stop maxTurns reached (MAX_TURNS) or participant left (FORFEIT)
```

1. **The board:** `size × size` cells (5, from the content). Each cell carries a club (`id`, localized name, optional colour if in the catalog) and one question kind: `UCL_WINNER`, `BALLON_DOR`, `WORLD_CUP_WINNER`, or `LEAGUE_GOALS`.
2. **Start positions:** the first mover stands on `(size - 1, size - 1)` (bottom right), the other on `(0, 0)` (top left). Start cells are ordinary cells holding a piece; their questions are never asked. Coordinates are `{ row, col }` with row 0 at the top; the app renders the board **left to right even in Arabic** so both players see the same geometry.
3. **A turn (`turnMs`, default 20000, DEC-100 c):**
   - At turn start the server computes the mover's **reachable cells**: open cells directly above, below, left, or right (never diagonal), excluding closed cells and the cell holding the opponent's piece.
   - If the mover has **0 reachable cells**, they are **trapped**: the board ends immediately and the other player wins (`reveal.outcome: "TRAPPED"`, `points.roundWin`).
   - Otherwise the server emits `siege:turn` with `turnNo`, `participantId`, `turnDeadlineAt`, and `reachable`.
   - The mover sends one command `siege:move { roundNo, cell, answer: { text } }` (picking the cell and typing happen on the device; only the pair is sent).
   - The server checks in this exact order and returns the first failure as an **ack refusal that does not spend the turn**:
     1. `NOT_YOUR_TURN`
     2. `CELL_NOT_REACHABLE` (out of bounds, not an orthogonal neighbour, closed, or holding a piece)
     3. `EMPTY_ANSWER`
     4. `ANSWER_WINDOW_CLOSED` (after `turnDeadlineAt + latencyGraceMs`)
   - Then `AnswerChecker.judgeTypedText` judges the text against slot `row × size + col` (typo tolerance, §5.3):
     - **Right and not used yet in this battle:** the mover moves to `cell`; the cell they left becomes **closed by them** (`closedBy: participantId`). The matched player's catalog entity id joins the battle's used set. Server emits `siege:moved`.
     - **Right but already used** (by anyone, earlier in this battle, on any cell or earlier board): the turn is spent, the target cell becomes **closed (burnt, `closedBy: null`)**, and the mover stays. Server emits `siege:missed { reason: "PLAYER_ALREADY_USED", usedName }`.
     - **Wrong:** the target cell becomes **closed (burnt, `closedBy: null`)**, and the mover stays. Server emits `siege:missed { reason: "WRONG", text? }` (`text` only when `showWrongAnswers` is true, DEC-60).
   - **Timeout:** at `turnDeadlineAt` the server picks one reachable cell with the battle's seeded random source, closes it (`closedBy: null`), keeps the mover in place, and emits `siege:missed { reason: "TIMEOUT" }`.
   - **Next turn:** always alternates to the other player (a right move never grants an extra turn).
4. **The used set** is **per battle** (carried across boards via `carryOver`), keyed by catalog entity id, never by typed text. Typing «رونالدو» on Inter's «ذهبية» cell resolves to Ronaldo Nazário and marks only him used, not Cristiano Ronaldo.
5. **End and result:**
   - Every turn closes exactly one cell, so a board finishes within `size² − 2` turns (`23` on a 5×5 board).
   - Safety stop `maxTurns` (default `size²` = 25, DEC-100 d) should never fire; if it ever does, the runner logs a warning and ends the board as `MAX_TURNS`: the player with more reachable cells wins, equal is a draw (`points.roundDraw`).
   - Leaving mid-board awards the board to the opponent (`FORFEIT`, no points), as `GRID`.
   - **Reveal (`round:result`):** final closed-cell ownership (`closedBy`: `participantId`, `null` for burnt, or `"OPEN"`), both paths (cells stood on, in order), `trappedId` (when `TRAPPED`), and up to `revealAnswersPerCell` (default `2`) right names per burnt cell when `revealAnswersAtEnd` is true.

### 25.3 Hidden information

Nothing is secret between the players except the right answers (§7): the board, positions, closed cells, used names, and current turn are public. A wrong typed text is sent in `siege:missed` only when `showWrongAnswers` is true (DEC-60).

### 25.4 The four question kinds

"Played for the club" means the player holds the club's `club:<qid>` press card (the same senior-spell membership `HIGH_PRESS`, `RADAR`, and `WHO_HOLDS` use). **He does not have to be at the club now, and the honour does not have to be won with that club** (product owner, 2026-12-05: «مان يونايتد + ذهبية» accepts Cristiano Ronaldo).

| Kind | Arabic title | English title | Right when |
|---|---|---|---|
| `UCL_WINNER` | «لاعب لعب في {club} وكسب دوري الأبطال (مع أي نادي)» | "Played for {club} and won the Champions League (with any club)" | Played for `{club}` and radar profile `uclTitles ≥ 1` |
| `BALLON_DOR` | «لاعب لعب في {club} وكسب الكرة الذهبية» | "Played for {club} and won the Ballon d'Or" | Played for `{club}` and `ballonDor ≥ 1` |
| `WORLD_CUP_WINNER` | «لاعب لعب في {club} وكسب كأس العالم» | "Played for {club} and won the World Cup" | Played for `{club}` and `worldCupStatus = CHAMPION` |
| `LEAGUE_GOALS` | «لاعب جاب {n} جول أو أكتر في الدوري مع {club}» | "Scored {n}+ league goals for {club}" | Sum of league goals over all spells at `{club}` ≥ `n` (default 100, DEC-100 e) after quality filters (07 §5.10) |

### 25.5 Protocol (contract: `api/WEBSOCKET.md` §3, §4.3, §8e)

| Direction | Message | Payload |
|---|---|---|
| C→S | `siege:move` | `{ roundNo, cell: { row, col }, answer: { text } }`; ack `{ accepted: true }` or refusal |
| S→C | `round:start` | Standard fields + `board: { size, cells: [{ club: { id, name }, kind, title, threshold? }] }`, `positions: { [participantId]: cell }`, `firstMoverId` |
| S→C | `siege:turn` | `{ roundNo, turnNo, participantId, turnDeadlineAt, reachable: cell[] }` |
| S→C | `siege:moved` | `{ roundNo, turnNo, participantId, from, to, answer: { entityId, name } }` |
| S→C | `siege:missed` | `{ roundNo, turnNo, participantId, cell, reason: "WRONG" \| "PLAYER_ALREADY_USED" \| "TIMEOUT", text?, usedName? }` |
| S→C | `round:result` | `reveal: { outcome: "TRAPPED" \| "MAX_TURNS" \| "FORFEIT", trappedId?, board: { closedBy: (participantId \| null \| "OPEN")[] }, paths: { [participantId]: cell[] }, answers?: { [cellIndex]: name[] } }` |

Refusals: `NOT_YOUR_TURN`, `CELL_NOT_REACHABLE`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET`.

### 25.6 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `SIEGE` | `{ size, cells: [{ club: { id, name: { en, ar } }, kind, threshold?, title: { en, ar } } × size²] }` | Slot `row × size + col`: every eligible pool player who fits that cell's rule |

- **One board = one question line** (as `HEX`). Key: `siege:` + hash of the ordered cell definitions.
- **Clubs:** drawn from clubs with at least `--siege-min-club-players` (default `150`) eligible pool players; a club repeats at most `--siege-max-club-repeats` (default `3`) times on a board.
- **Kinds:** a cell gets a kind only when its slot has at least `--siege-min-answers` (default `3`, DEC-100 f) eligible right players; no kind covers more than `--siege-max-kind-share` (default `0.4`) of a board.
- **Answers:** eligible pool players only (`config/fame.toml` / `kb_overrides/famous_players.csv`), ordered most popular first. Slot lists combine press cards (`club:<qid>`), radar profiles (`uclTitles`, `ballonDor`, `worldCupStatus`), and Wikidata club league goals (`core.career_spell.league_goals` + `kb_overrides/club_league_goals.csv`, 07 §5.10).
- **Difficulty** (1–5): from the share of famous players across cell answer lists, averaged over the board (as `HEX`).
- **Topics** (07 §5.9): a league when at least `--topic-board-share` of the board's clubs belong to it.
- **Generator:** `data/kb/sieges.py`, CLI `kb bundle --sieges N` (dev bundle `dev-0019` uses `--sieges 60`), read-only `kb siege:measure`, and review CSV `.out/siege-league-goals-review.csv`.

### 25.7 Bot

- **Move choice:** among its reachable cells, prefers a cell whose slot still has an unused right answer, then maximises `(bot reachable cells after move − 0.8 × opponent reachable cells after move)` (0.8 is a runner constant, not config; ties broken deterministically with the battle's seeded random source).
- **Answer:** knows an unused right name with its profile's `knowsAnswerByDifficulty` at the board's difficulty and sends it after `typingDelayMs`; otherwise sends a plausible wrong name (or times out, per `guessChance`) so the cell closes.

### 25.8 Configuration (`gameTypes.SIEGE`, Pending items in DEC-100)

| Key | Default (dev) | Decision |
|---|---|---|
| `enabled` | `true` | — |
| `players` | `{ min: 2, max: 2 }` | DEC-61 (exactly 2) |
| `roundCount`, `targetScore` | `1`, `1` | DEC-100 (a) |
| `firstMover`, `firstMoverAfterRound1`, `rps.*` | `RPS`, `ALTERNATE`, as `GRID` | §9.1 |
| `turnMs` | `20000` | DEC-100 (c) |
| `maxTurns` | `25` (`size²`) | DEC-100 (d) |
| `showWrongAnswers` | `true` | DEC-60 |
| `revealAnswersAtEnd`, `revealAnswersPerCell` | `true`, `2` | owner, 2026-12-05 |
| `points.roundWin`, `points.roundDraw` | `10`, `3` | DEC-33 |
| `selection.difficulties` | `null` | DEC-64 |
| Generator: `--siege-goals-min` | `100` | DEC-100 (e) |
| Generator: `--siege-min-answers` | `3` | DEC-100 (f) |
| In the random segment pool | `no` | DEC-100 (b) |

### 25.9 How it fits the engine

- **No engine change required:** uses existing `LiveBattle`, `RoundRunner`, RPS first-mover (§9.1), `UsedAnswers` carried across boards via `carryOver`, `AnswerChecker.judgeTypedText`, `singleGameQueues`, and `players: { min: 2, max: 2 }`.
- **Rules:** pure `battles/domain/games/siege-rules.ts` (`SiegeRules`): reachable cells, move/miss/timeout application (timeout picks a reachable cell via injected chooser), trapped check at turn start, paths, `MAX_TURNS` resolution, and reveal.
- **Runner:** `SiegeRoundRunner` (`battles/application/rounds/siege-round-runner.ts`) judges typed answers against slot `row * size + col`, checks battle-wide `UsedAnswers`, manages the single turn timer, drives `SiegeBot`, and builds public snapshots.
- **Actions:** `SIEGE_MOVE` (`cell`, `is_correct`, `answer_entity_id`, `answer_text`, `answer_match`), `TURN_TIMEOUT` (`cell`). Question stats count wrong `SIEGE_MOVE` actions as wrong answers.
- **End reasons:** `TRAPPED`, `MAX_TURNS`, `FORFEIT`.
- **Snapshot `currentRound`:** `{ roundNo, phase, board, closedBy, positions, paths, usedNames, turnOf, turnNo, turnDeadlineAt, reachable }`.

### 25.10 Build order (N16)

1. **Docs:** this section, 07 §5.8/§5.10, `WEBSOCKET.md` §3/§4/§8e, DEC-100, ROADMAP N16, GLOSSARY.
2. **Data (league goals):** `0011_spell_goals.sql`, Wikidata `P1351`/`P1350` ingest, quality filters, `kb_overrides/club_league_goals.csv`, tests.
3. **Data (generator):** `kb/sieges.py`, `kb siege:measure`, `.out/siege-league-goals-review.csv`, `bundles/dev-0019`, tests.
4. **Backend (content):** Prisma enum migration for `SIEGE`, `bundle-parser.ts` validation, import of `dev-0019`.
5. **Backend (rules, runner, bot, e2e):** `siege-rules.ts`, `siege-round-runner.ts`, `siege-bot.ts`, config, gateway `siege:move`, e2e tests (bot + 2 humans).
6. **REST contract:** OpenAPI snapshot + regenerated mobile REST client.
7. **Mobile (data layer):** `GameType.siege`, `games/siege/` (freezed models, events, parser, snapshot, reducer, actions), registry, room limits, placeholder screen, unit tests, `test_live/siege_battle_live_test.dart`.
8. **Mobile (screens):** built only once `design/preview/project/Siege*.dc.html` artboards exist on the canvas.

### 25.11 As built (2026-12-05)

- **Data (`data/`):** migration `0011_spell_goals.sql` adds `league_goals` and `league_apps` to `core.career_spell`; `kb/ingest.py` reads `pq:P1351` and `pq:P1350`; `kb/club_goals.py` filters missing apps, implausible goal rates (`2 * goals > 3 * apps`), and goalkeepers (`pos:GK`), sums repeated spells, and merges `kb_overrides/club_league_goals.csv`; `kb/sieges.py` builds 5×5 boards, `kb siege:measure` reports pool coverage, and `bundles/dev-0019` ships 60 boards (2,000 total rounds). Note: `--siege-min-club-players` (default 150) counts total career players holding `club:<qid>` in `player_facts` so 147 clubs qualify, while cell answer slots restrict strictly to `eligible` famous players (`config/fame.toml`).
- **Backend (`apps/backend/`):** migration `20261205030000_siege_game_type` adds `'SIEGE'` to `battle_game_type`; `bundle-parser.ts`, `question-rules.ts`, and `engine-content.ts` validate and map boards; `SiegeRules` (`domain/games/siege-rules.ts`), `chooseSiegeCell` (`domain/bots/siege-bot.ts`), and `SiegeRoundRunner` (`application/rounds/siege-round-runner.ts`) run boards with zero engine changes; `battles.gateway.ts` handles `siege:move`. In `config/battles.dev.json`, `targetScore` is set to `null` (with `roundCount: 1`, `points: { roundWin: 10, roundDraw: 3 }`) so a 2-round private room plays both boards instead of ending at 10 ≥ 1, while the schema still accepts any positive `targetScore` for DEC-100 (a).
- **Mobile (`apps/mobile/`):** `openapi/openapi.json` and `packages/api_client` regenerated with `SIEGE`; `GameType.siege` and `features/battles/games/siege/` (freezed models, reveal reader, events, parser, snapshot reader, reducer, `SiegeActions`, `SiegeScreen` placeholder) wired into registry and `test_live/siege_battle_live_test.dart`. `GameType.siege` is kept out of `playableGameTypes` until `design/preview/project/Siege*.dc.html` artboards exist and screens are built.

## 26. `FORGED` (مضروبة, N15)

Chosen by the product owner on 2026-12-05 (DEC-99; artboards `Forged*.dc.html`, canvas page `forged`). Each player gets a **real match card** and forges one name on the card the opponent will check; at the same time each checks the card the opponent forged for them. Both play at once, so there is no first mover.

### 26.1 Where it plays

- **Exactly 2 players** (§18.1): random matchmaking (single-game queue), the Play tab and GameSetup, and rooms of exactly 2. Rooms of 3 or more are not designed.
- **Not in the random segment pool** by default (DEC-99 a). Matchmaking falls back to a bot (§26.7).
- `roundCount` rounds (default 3, DEC-99 b). The battle is won on total points (the engine's scores, §6).

### 26.2 The card

One real match: a title (competition, stage and season, in each locale), the date, the home and away team, the score (with extra time and the shootout when there was one), the goals in minute order (`minute`, `team`, `scorer`, `assist` or none, `penalty`, `ownGoal`), and per team **four starters — one from each line (`GK`, `DEF`, `MID`, `FWD`)** (shirt number, line, exactly one `captain`) plus the bench. Goal minutes are shown for context and are never forgeable.

Why 4 starters per team instead of all 11 (product owner, 2026-12-07): asking players to scan and remember 22 starters in 35 seconds made every match a lineup-memory test and let a forger hide behind an obscure fullback. Showing one famous starter per line — goalkeeper, defender, midfielder and forward, always including the captain on his line — keeps the exact same pitch layout while making every slot recognisable.

Every forgeable name is a **card slot** with a stable id, computed the same way by the server and the app from the card:
- `G<i>S` the scorer of goal `i`; own goals have no forgeable slot. The assister is not shown on the card and is never forged (product owner, 2026-12-07: a goal and its assist on one line made the card unreadable); the data still carries `assist` for judging, and the server sends `assist: null`;
- `H<j>` / `A<j>` the home / away starter `j` (`0..3`, in `GK`, `DEF`, `MID`, `FWD` order);
- `HC` / `AC` the home / away captain;
- `SC` the final score (product owner, 2026-12-07). It is forged with two whole numbers, one per team (`lie: { score: { home, away } }`, 0..99, digits only), never with text; a lie equal to the real score is refused `LIE_IS_THE_TRUTH`. The investigator accuses it by typing the real score the same way (`truth: { score }`); it counts as the real score when both numbers match (`FOUND_AND_NAMED`), else `FOUND_ONLY`. The goals on the card stay as they are, so a careful investigator can count them (the forger takes that risk). It belongs to the `GOALS` part for the lens. A forge timeout never forges the score (it has no list of legal lies). In payloads its lie and truth are `{ entityId: "SC", name: "2-1" }`.

### 26.3 A round

```mermaid
stateDiagram-v2
  [*] --> FORGE: round:start, then forged:forge to each (the true card going to the opponent)
  FORGE --> INVESTIGATE: both forged (or forgeDeadlineAt: the server forges a random legal lie)
  INVESTIGATE --> [*]: both gave a verdict (or investigateDeadlineAt), round:result
```

1. **Deal:** the round's line holds two cards (§26.6); the server gives one to each player at random, so the two never check the same match.
2. **Forge (`forgeMs`, 25 s):** each player sees the **true** card the opponent will check, and changes one name, or sends it clean with the bluff tool (§26.5). Legal lies, judged by the answer checker against the card's squads (§26.6):
   - a scorer slot: any other player of **that goal's team in that match** (all real starters — shown or unshown — or bench);
   - a starter slot: a **bench** player of the same team **and the same line** (product owner, 2026-12-08: a forward comes off for a forward), never another real starter; another line is refused `WRONG_POSITION`; the captain's starter slot cannot be swapped (`CAPTAIN_CANNOT_BE_SWAPPED`). The app swaps without typing: the forger drags a bench player onto a starter, or taps the substitute button on a bench player and then the starter (`lie: { entityId }`). Each bench player carries his line (`benchLines` in the bundle, `bench: [{ entityId, name, line }]` on the card); a card without lines (an older bundle) allows the whole bench;
   - a captain slot: another **shown starter** of the same team, who then wears the armband.
   Refusals keep the window open: `NOT_FORGEABLE`, `CAPTAIN_CANNOT_BE_SWAPPED`, `LIE_NOT_IN_MATCH`, `LIE_IS_THE_TRUTH`, `ALREADY_FORGED`, `NOT_FORGING`, `EMPTY_ANSWER`. At the deadline the server forges a random legal lie for whoever has not (DEC-99 c), preferring a starter slot.
3. **Investigate (`investigateMs`, 35 s):** when both forges are in (or at the deadline), each player gets the card the opponent forged for them. The lie looks exactly like a true name. One verdict: accuse a slot and type the real name, or call the card clean. The lens tool may come first (§26.5). Refusals: `ALREADY_ANSWERED`, `UNKNOWN_SLOT`, `NOT_INVESTIGATING`, `EMPTY_ANSWER`. No verdict by the deadline counts as fooled.
4. **Reveal:** both cards flip; the forged name gets the stamp with the truth beside it.

### 26.4 Points per round (all Pending in DEC-99 d)

| The investigator's verdict | Forged card | Clean card |
|---|---|---|
| Accused the forged slot and named the truth | investigator `foundAndNamed` (3) | — |
| Accused the forged slot, wrong name | investigator `foundOnly` (1) | — |
| Accused another slot | forger `fooled` (2) | forger `fooled` (2) |
| Called it clean | forger `fooled` (2) | investigator `cleanCalled` (3) |
| No verdict | forger `fooled` (2) | forger `fooled` (2) |

Both directions are scored each round. `winnerParticipantIds` of `round:result` holds the player with more points in that round (empty on a tie).

### 26.5 Tools (once per battle each, DEC-99 f)

- **«سيبه نضيف» (`CLEAN_BLUFF`):** as forger, send the card unchanged; it is your forge for the round.
- **«العدسة» (`LENS`):** as investigator, before your verdict, learn the forged part of your card: `GOALS`, `LINEUP`, `CAPTAIN` or `CLEAN`. Never the slot. Only you learn it.

### 26.6 Content and generator

| `gameType` | Content | Accepted answers |
|---|---|---|
| `FORGED` | `{ cards: [Card ×2] }`, a `Card` being `{ title: { en, ar }, date, home, away, score: { home, away, extraTime, shootout: { home, away } \| null }, goals: [{ minute, team: HOME \| AWAY, scorer, assist \| null, penalty, ownGoal }], lineups: { home: { starters: [{ player, shirtNumber, line, captain } ×4], otherStarters: [player], bench: [player] }, away: … } }` | Card `k` owns slots `6k + 0` home squad (shown starters, `otherStarters` and bench), `+1` away squad, `+2` home bench, `+3` away bench, `+4` home shown starters, `+5` away shown starters |

Why two cards in one line: the engine serves one line per round, and each player needs a different match. The generator pairs neighbours in difficulty, so the round is fair, and the line takes the harder card's difficulty.

The squads in a card's six slots are what judges every typed name: a lie is judged against the slot its rule allows (§26.3 step 2), and a typed truth against the squad of the forged slot's team, then compared with the true player. `otherStarters` stays on the server (never sent to the app) so real starters who are not one of the four shown on the pitch still count in the match squad for goals and assists without ever entering the bench pool.

Generator (`kb bundle --forged-cards N`, 07 §5.8), from the D.3 match tables (`core.match`, `core.goal`, `core.lineup_slot`). A match qualifies only when it is usable; each team has 11 starters in the source lineup (so starters and bench are known accurately), exactly one captain who is a linked catalog player with a known line, at least one linked catalog starter on each of the four lines (`GK`, `DEF`, `MID`, `FWD`), and at least one linked bench player; the goal rows equal the score; every scorer and assister is linked and in his team's squad (an own goal's scorer in the other team's squad). Per side, the generator picks the captain for his line and the best-known catalog starter (famous flag, then sitelinks) for each of the other three lines; the remaining catalog starters go to `otherStarters`. Default competitions: the knockout stages (`ROUND_OF_16` to `FINAL`) of the Champions League, Europa League, UEFA Super Cup, Supercopa de España, Copa del Rey and FA Cup (`--forged-competitions`), with at least `--forged-min-famous-share` (0.6) of the 8 shown starters eligible under the fame gate (`config/fame.toml`). Difficulty 1–5 from that famous share and the stage (finals easiest). Topics: both competitions. Keys: the two cards' keys (competition, season, stage, leg, teams) joined by `+`.

**Measured on 2026-12-07 (`kb forged:measure`, dev knowledge base, 4-starter cards): 236 cards qualify, so 118 lines** (up from 72 cards / 36 lines under the 11-starter rule: Champions League 10 finals, 36 semi-finals, 52 quarter-finals, 71 round of 16; Europa League 25; FA Cup 17; Copa del Rey 14; Supercopa de España 6; UEFA Super Cup 5), seasons 2013–2026. The main remaining filters: too few famous shown starters (344), captain outside the catalog (250), missing a line in the catalog (142), no stored lineup (124). World Cup lineups have no bench or captain in our data, and there is no lineup data before 2013.

### 26.7 Bot

- **Forge:** a random legal lie, the part by weight (`bot.forgeWeights`: starter 0.5, goals 0.4, captain 0.1), then a slot and a lie at random; while it still has the bluff, it sends the card clean with `cleanBluffChance` (0.3) in a round.
- **Investigate:** it plays from the truth with probabilities, as every bot here does: it finds the forged slot with `findChance[part]` (goals 0.65, starter 0.55, captain 0.6) times its profile's `knowsAnswerByDifficulty` at the line's difficulty, then names the truth with the same knowledge; otherwise it accuses a random slot or calls the card clean, half each. A clean card it calls clean with its knowledge. It does not use the lens. It answers after `typingDelayMs`.

### 26.8 Configuration (`gameTypes.FORGED`)

| Key | Default (dev) | Decision |
|---|---|---|
| `roundCount` | 3 | DEC-99 b |
| `firstMover` | `NONE` | decided: simultaneous |
| `forgeMs`, `investigateMs` | 25000, 35000 | DEC-99 e |
| `points.foundAndNamed`, `foundOnly`, `fooled`, `cleanCalled` | 3, 1, 2, 3 | DEC-99 d |
| `tools.cleanBluff`, `tools.lens` (uses per battle) | 1, 1 | DEC-99 f |
| `autoForgeWeights` (forge timeout) | goals 4, starter 5, captain 1 | DEC-99 c |
| `bot.forgeWeights`, `bot.findChance`, `bot.cleanBluffChance` | as §26.7 | DEC-99 g |
| Random segment pool | not in it | DEC-99 a |

### 26.9 Build order (N15)

1. **Design and contract:** this section, `WEBSOCKET.md` rows and §8f, DEC-99, ROADMAP N15, GLOSSARY, 07 §5.8.
2. **Data:** the generator, `kb forged:measure`, the bundle.
3. **Backend:** content, rules, runner, bot, gateway, config, e2e (with a leak test: the investigator receives nothing about the forge before `round:result`, except their own lens answer).
4. **Mobile:** data layer, then the screens from the artboards, then the Play tab.

**As built (2026-12-05):** all four steps. Mobile: `games/forged/` (screens from `ForgedPlay` and `ForgedDesk`, goldens in Arabic and English, a live flow test), on the Play tab. Not built: the segment summary `ForgedResult` (no game has a per-segment summary yet; the battle end screen covers it), the «الجولة الجاية» button (the server starts the next round itself, as in every game), and `test_live/forged_battle_live_test.dart`. Two screens the artboards do not draw: after you forge, and after your verdict, the bottom panel says what you sent and that the rival is still going.
