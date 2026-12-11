# WebSocket Contract — Real-Time Quiz Battles (v1)

Transport: **Socket.IO** (via `@nestjs/websockets` + `@nestjs/platform-socket.io`), namespace **`/battles`**.

Design rules:
- The server is authoritative. WebSocket delivery is treated as **unordered, at-least-once, lossy**; durability lives in PostgreSQL.
- Battles have **2..N participants**. A participant is a `HUMAN` or a `BOT` (ADR-0010). Random matchmaking is always 1v1; private rooms can be larger (DEC-38).
- Every battle plays one **game type** (`gameType`: `BUZZER`, `CAREER`, `WHO_IS_PLAYER`, `GRID`; ADR-0015). Game mechanics: `architecture/08-battle-games.md`. Answers are **typed text**, judged on the server against the round's accepted answers with typo tolerance; no suggestions (DEC-55, ADR-0021).
- Rule values (round count, timers, scoring, room size, bot wait) come from config and stay TBD (DEC-31..33, 38..44, 54, 60, 61).
- **Room lifecycle commands are REST** (`API.md` §6.7: create, join by code, leave, remove, start, close). This namespace **pushes** lobby changes and carries all battle traffic.

## 1. Connection

```js
io("wss://<host>/battles", { auth: { token: "<accessToken>" }, transports: ["websocket"] })
```

- The token goes in the handshake `auth`, never in the query string. Outside production, namespace `/_dev/socket` (`whoami`) exercises this check until `/battles` exists.
- Invalid/expired token → connection refused with `connect_error` `{ code: "UNAUTHENTICATED" }`.
- Account suspended, deleted or pending deletion (or no username yet: `PROFILE_SETUP_REQUIRED`) → refused with `{ code: "ACCOUNT_DISABLED" }`.
- On connect, the server reads the user's current activity (queue, room, battle) and joins the socket to the matching channels (`room:{roomId}`, `battle:{battleId}`). The client then sends `room:resync` / `battle:resync` to get a snapshot.
- **P8e (designed, 03 §3.6):** the app keeps this socket open while signed in and in the foreground, not only on battle screens. Open sockets make the player `ONLINE` to friends (unless hidden) and deliver `room:invite`.
- One user may have several sockets (devices). Events go to every socket of the user, but only one socket may send answers for a battle: the *active socket*. It is the first that emitted `battle:ready`, and it moves to the socket that most recently sent `battle:resync` (a reconnecting device takes over).
- Before the access token expires the server emits `auth:expiring`; the client sends `auth:refresh { token }` with a new access token. Revoked session → server emits `auth:revoked` and disconnects.

## 2. Envelopes

Client → server: every command carries a `clientMsgId` (UUID v4) and is sent **with a Socket.IO acknowledgement callback**.

```json
{ "clientMsgId": "6f1c...", "battleId": "0193...", "...": "command fields" }
```

Ack (always returned, also for duplicates):

```json
{ "clientMsgId": "6f1c...", "accepted": true }
{ "clientMsgId": "6f1c...", "accepted": false, "code": "ROUND_CLOSED" }
{ "clientMsgId": "6f1c...", "accepted": true, "data": { } }   // a few commands return private data (mines:bury)
```

Server → client: every battle event carries a monotonically increasing `seq` and the server time. `seq` is counted per player of the battle (ADR-0038): a broadcast moves every player's `seq` by one, a private event (for example `whoHolds:conditions`) moves only its receiver's, so no player sees a gap for an event that was not theirs. Two players may therefore see different `seq` numbers for the same broadcast; `battle:snapshot` returns the viewer's own. Room events carry a per-room `version` (the room row version) instead of `seq`.

```json
{ "battleId": "0193...", "seq": 7, "serverTime": "2026-11-07T19:00:03.120Z", "type": "round:start", "data": { } }
{ "roomId": "0193...", "version": 4, "serverTime": "2026-11-07T19:00:03.120Z", "type": "room:updated", "data": { } }
```

Matchmaking and session events (`matchmaking:*`, `error`) belong to no battle, so they carry no `seq`:

```json
{ "type": "matchmaking:queued", "serverTime": "2026-11-07T19:00:03.120Z", "data": { } }
```

Acks for malformed payloads use `INVALID_PAYLOAD`. A command for a battle that is not running (finished, or never existed) gets `NOT_PARTICIPANT`.

Clients track `lastSeq` per battle and `version` per room. A gap (`seq > lastSeq + 1`), an older room version, or a reconnect → send the matching resync command.

### Shared shapes

```ts
interface BattlePlayer {
  participantId: string;            // stable inside the battle; use it, not userId, to match events
  kind: 'HUMAN' | 'BOT';            // bots are always labeled (DEC-40)
  user?: PublicUser;                // HUMAN only
  bot?: { displayName: string; avatarUrl?: string | null };   // BOT only
  seat: number;
}
interface BattleRoomSnapshot {      // same shape as REST BattleRoom (API.md §5)
  id: string; code: string; status: 'LOBBY' | 'IN_BATTLE' | 'CLOSED';
  host: PublicUser; members: { user: PublicUser; joinedAt: string }[];
  maxPlayers: number; gameType: GameType; expiresAt: string; currentBattleId?: string | null;
}
type GameType = 'BUZZER' | 'CAREER' | 'WHO_IS_PLAYER' | 'GRID' | 'MINES' | 'AUCTION' | 'VAULT' | 'HEX' | 'LINEUP'
  | 'ONE_TWO' | 'BRIDGE' | 'THREAD' | 'IMPOSTER' | 'HIGH_PRESS' | 'RADAR' | 'EXCLUSIVE' | 'WHO_HOLDS' | 'SIEGE'; // clients must tolerate unknown values
type AnswerKind = 'PLAYER' | 'CLUB' | 'NATIONAL_TEAM' | 'COUNTRY' | 'COMPETITION' | 'COACH' | 'NUMBER';
type Answer = { text: string } | { number: number };                     // text: at most answers.maxLength characters (DEC-55, ADR-0021)
interface EntityRef { entityId: string; name: string; logoUrl?: string } // name in the viewer's locale; logoUrl (https) only for a
                                                                         // club, national team or country that has one (07 §5.11, added 2026-12-11)
interface GridCriterion { kind: 'CLUB' | 'NATIONALITY' | 'COMPETITION_WON'; entity: EntityRef }
interface PressCard {                // HIGH_PRESS constraint card (08 §20.2)
  cardId: string;                    // stable: 'club:Q8682', 'league:premier-league', 'origin:country:Q79', 'era:1985-1990'
  group: 'ORIGIN' | 'POSITION' | 'ERA' | 'CLUB' | 'LEAGUE' | 'HONOUR';
  label: string;                     // in the viewer's locale, e.g. 'لعب في ريال مدريد'
}
```

## 3. Client → server commands

| Event | Payload | Rules | Ack errors |
|---|---|---|---|
| `time:sync` | `{ t0 }` (client ms) | Any time | — (ack carries `{ t0, serverTime }`) |
| `matchmaking:join` | `{ clientMsgId, gameType? }` | Caller has no other activity (queue, room, battle). No `gameType`: the one random queue, segments drawn from the pool (DEC-59, 08 §19.3). A `gameType` only where `matchmaking.singleGameQueues` is on (development) | `PLAYER_BUSY`, `RATE_LIMITED`, `GAME_TYPE_UNAVAILABLE` |
| `matchmaking:leave` | `{ clientMsgId }` | — (no-op if not queued) | — |
| `room:resync` | `{ clientMsgId, roomId }` | Caller is a member | `ROOM_NOT_FOUND` (the ack carries `data: { room: BattleRoomSnapshot }`) |
| `battle:ready` | `{ clientMsgId, battleId }` | Participant; battle `WAITING_READY`; sets the active socket | `NOT_PARTICIPANT`, `INVALID_STATE` |
| `battle:continue` | `{ clientMsgId, battleId }` | «نكمل» (08 §2.5, ADR-0042): you are ready for the next round or segment. Only while the battle holds; once per hold, a second one is acknowledged and changes nothing | `INVALID_STATE` (no hold), `NOT_ACTIVE_SOCKET` |
| `battle:rps-pick` | `{ clientMsgId, battleId, attempt, choice: "ROCK" \| "PAPER" \| "SCISSORS" }` | Game types with `firstMover: "RPS"` (08 §9.1, ADR-0023). Active socket; battle `PICKING_FIRST`; once per attempt, received ≤ `pickDeadlineAt + latencyGrace` | `ALREADY_PICKED`, `ATTEMPT_NOT_CURRENT`, `PICK_WINDOW_CLOSED`, `INVALID_STATE`, `NOT_ACTIVE_SOCKET` |
| `round:buzz` | `{ clientMsgId, battleId, roundNo }` | Reveal-and-buzz games. Active socket; round `REVEALING` or `FINAL_WINDOW`; sender not locked out; nobody holds the buzz. The first accepted buzz wins (server arrival order) | `BUZZ_TAKEN`, `LOCKED_OUT`, `ROUND_CLOSED`, `ROUND_NOT_CURRENT`, `WRONG_GAME_TYPE`, `NOT_ACTIVE_SOCKET`, `PARTICIPANT_FORFEITED` |
| `round:answer` | `{ clientMsgId, battleId, roundNo, answer: Answer }` | Reveal-and-buzz games. Only the buzz holder, once per buzz, received ≤ `answerDeadlineAt + latencyGrace`. `{ number }` when the round's `answerKind` is `NUMBER`, `{ text }` otherwise (the other one gets `INVALID_PAYLOAD`). Correctness arrives as an event, not in the ack | `NOT_BUZZ_HOLDER`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER` (blank after normalizing, or too long), `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `grid:claim` | `{ clientMsgId, battleId, roundNo, cell: { row, col }, answer: { text } }` | `GRID`. Sender's turn, received ≤ `turnDeadlineAt + latencyGrace`; cell free; the text must not name a player already used on this board | `NOT_YOUR_TURN`, `CELL_TAKEN`, `PLAYER_ALREADY_USED`, `EMPTY_ANSWER`, `TURN_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `grid:skip` | `{ clientMsgId, battleId, roundNo }` | `GRID`. Sender's turn | `NOT_YOUR_TURN`, `TURN_CLOSED` |
| `mines:bury` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `MINES` (08 §10). Round in `BURYING`, received ≤ `buryDeadlineAt + latencyGrace`; fewer than `minesPerPlayer` buried. A name outside the category uses one of `burying.maxWrongTries`. The accepted ack carries `data: { mines: [{ player: EntityRef, auto }], wrongTriesLeft }`, private to the burier | `NOT_IN_CATEGORY`, `ALREADY_BURIED`, `ALL_MINES_BURIED`, `NO_TRIES_LEFT`, `BURY_WINDOW_CLOSED`, `EMPTY_ANSWER`, `NOT_ACTIVE_SOCKET` |
| `mines:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `MINES`. Sender's turn, received ≤ `turnDeadlineAt + latencyGrace`. The outcome arrives as `mines:answered`; with `ownMine: "REJECT"` naming your own live mine is refused and the turn goes on | `NOT_YOUR_TURN`, `OWN_MINE`, `EMPTY_ANSWER`, `TURN_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `mines:scan` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `MINES`. Sender's turn; detector uses left. Costs `detector.costMs` of the turn | `NOT_YOUR_TURN`, `NO_DETECTOR_LEFT`, `EMPTY_ANSWER`, `TURN_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `auction:pick` | `{ clientMsgId, battleId, roundNo, list }` | `AUCTION` (08 §11). The picker, round in `PICKING`, `list` 0..2, received ≤ `pickDeadlineAt + latencyGrace` | `NOT_YOUR_PICK`, `INVALID_LIST`, `PICK_WINDOW_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `auction:bid` | `{ clientMsgId, battleId, roundNo, amount }` | `AUCTION`. Sender's bidding turn; the first bid ≥ `bidding.minOpeningBid`, later bids above the current one, never above the answer count (equal = all-in) | `NOT_YOUR_TURN`, `BID_TOO_LOW`, `BID_TOO_HIGH`, `TURN_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `auction:call` | `{ clientMsgId, battleId, roundNo }` | `AUCTION`. Sender's bidding turn, after at least one bid | `NOT_YOUR_TURN`, `NOTHING_TO_CALL`, `TURN_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `auction:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `AUCTION`. The prover during `PROVING`, or the stealer during `STEALING`, before the deadline plus grace. The outcome arrives as `auction:answered` | `NOT_YOUR_TURN`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `vault:try` | `{ clientMsgId, battleId, roundNo, answers: number[] }` | `VAULT` (08 §12). `answers` is one non-negative integer per question (single or multi-digit, up to 9999); the sender is not locked out; received ≤ `roundDeadlineAt + latencyGrace`. A wrong try is acked as `{ accepted: true, data: { opened: false, lockedUntil, tries } }` to the sender only; a right one ends the round | `INVALID_CODE`, `LOCKED_OUT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `hex:pick` | `{ clientMsgId, battleId, roundNo, cell, clear? }` | `HEX` (08 §13). The player on turn, in `PICKING`, ≤ `pickDeadlineAt + latencyGrace`; an open `cell` (0-based, row by row), or with `clear: true` an opponent's cell while clears are left | `NOT_YOUR_PICK`, `INVALID_CELL`, `CELL_TAKEN`, `CELL_NOT_OPPONENTS`, `NO_CLEARS_LEFT`, `PICK_WINDOW_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `lineup:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `LINEUP` (08 §14). Anyone not locked out, while the round is open. The server decides what the name is: a starter in an empty slot (placed), a shown name while the fake is not found (an accusation, one per player per round), or a wrong name (a lockout). The ack carries `data: { result: "PLACED" \| "WRONG" \| "ACCUSED_RIGHT" \| "ACCUSED_WRONG", slot?, lockedUntil }`, only to the sender | `LOCKED_OUT`, `ALREADY_TAKEN` (a placed starter, or the fake once found: no penalty), `ACCUSATION_USED`, `ALREADY_TRIED` (the same wrong name again: no new lockout), `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `oneTwo:pass` | `{ clientMsgId, battleId, roundNo, passType }` | `ONE_TWO` (08 §15). The passer only, while picking: one of the pass types of the last `oneTwo:offer` (`FACED_IN_FINAL`, `FACED_IN_KNOCKOUT`, `SCORED_IN_SAME_MATCH`, `ASSIST_GIVEN`, `ASSIST_RECEIVED`, `SCORED_AGAINST`, `CONCEDED_TO`, and from 2026-12-07 `WON_FINAL_WITH`, `BEAT_IN_FINAL`, `LOST_FINAL_TO`, `BEAT_CLUB_IN_FINAL`, `LOST_FINAL_TO_CLUB`, `SCORED_FOR_IN_FINAL`, `FINAL_SCORER_FOR`, `SCORED_AGAINST_IN_FINAL`, `CONCEDED_IN_FINAL_TO`; 08 §15.4). An app shows a type it does not know by its code, so new types never break an older app | `NOT_YOUR_TURN`, `NOT_OFFERED`, `ALREADY_PASSED`, `PICK_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `oneTwo:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `ONE_TWO`. The receiver only, once per pass. The server judges the text against the ball's links of the picked pass type. The ack carries `data: { result: "RETURNED" \| "WRONG" \| "BURNED" }`, only to the sender | `NOT_YOUR_TURN`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `bridge:pick` | `{ clientMsgId, battleId, roundNo, line }` | `BRIDGE` (08 §16). The player on turn, while picking: an open line of the board (numbered as in `round:start`) | `NOT_YOUR_TURN`, `INVALID_LINE`, `LINE_TAKEN`, `PICK_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `bridge:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `BRIDGE`. The player on turn, once per picked line. The server judges the text against the players who scored against both clubs of the line. The ack carries `data: { result: "RIGHT" \| "WRONG" \| "USED" }`, only to the sender (`USED`: a scorer already named right on this board) | `NOT_YOUR_TURN`, `ANSWER_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `thread:answer` | `{ clientMsgId, battleId, roundNo, room, answer: { text } }` | `THREAD` (08 §17). Your current room (0-based), any time the round is open and you are not locked out. The server judges the text against the one answer of your room, or of the next room while you are jumping. The ack carries `data: { result: "RIGHT" }` or `data: { result: "WRONG", lockedUntil }`, only to the sender | `NOT_YOUR_ROOM`, `LOCKED_OUT`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `thread:jump` | `{ clientMsgId, battleId, roundNo, room }` | `THREAD`. Once per thread, not in the last room: your room's question becomes its jump question, whose answer is the next room's; a right answer skips both rooms, a wrong one spends the jump. The ack carries `data: { question, slot }` (the jump question in your language) | `NOT_YOUR_ROOM`, `NO_JUMP_LEFT`, `JUMP_NOT_ALLOWED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `imposter:clue` | `{ clientMsgId, battleId, roundNo, text }` | `IMPOSTER` (08 §18), rooms only. On your turn: 1 to `maxClueLength` (40) characters, trimmed. The server refuses a clue that names any catalog player (a full name, an alias or a distinctive name word such as "Messi"), not only the secret's; you may try again within your turn. Clubs, countries, positions and numbers are fine | `NOT_YOUR_TURN`, `EMPTY_CLUE`, `CLUE_TOO_LONG`, `CLUE_NAMES_A_PLAYER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `imposter:vote` | `{ clientMsgId, battleId, roundNo, participantId }` | `IMPOSTER`. During the vote: whom you think the imposter is, changeable until `voteDeadlineAt` | `VOTE_WINDOW_CLOSED`, `CANNOT_VOTE_FOR_YOURSELF`, `UNKNOWN_PARTICIPANT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `imposter:guess` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `IMPOSTER`. Only a caught imposter, once, before `guessDeadlineAt`: the secret player's name, judged like any typed answer. The ack carries `data: { result: "RIGHT" \| "WRONG" }` | `NOT_THE_IMPOSTER`, `GUESS_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `press:stack` | `{ clientMsgId, battleId, roundNo, cardId }` | `HIGH_PRESS` (08 §20). The player on turn, while `canStack`: one of the cards of their current `press:turn`. The card joins the stack, the pot rises to the next step and the turn passes | `NOT_YOUR_TURN`, `CARD_NOT_DEALT`, `STACK_FULL`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `press:challenge` | `{ clientMsgId, battleId, roundNo }` | `HIGH_PRESS`. The player on turn, when the last card was stacked by another player (never against the base card): «أثبت!», the last stacker must prove the stack | `NOT_YOUR_TURN`, `NOTHING_TO_CHALLENGE`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `press:claim` | `{ clientMsgId, battleId, roundNo }` | `HIGH_PRESS`. The player on turn proves the stack themselves: `claimsPerRound` (1) per player and round, from depth `claimMinDepth` (3). A wrong proof gives the pot to the last stacker | `NOT_YOUR_TURN`, `CLAIM_USED`, `CLAIM_TOO_EARLY`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `press:prove` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `HIGH_PRESS`. The prover only, one try, ≤ `proveDeadlineAt + latencyGrace`: one footballer who fits every card on the stack, judged by the catalog and the player facts. The ack carries `data: { result: "RIGHT" \| "WRONG" \| "BURNED" }`, only to the sender (`BURNED`: named in a proof earlier in this battle). Any result closes the round; an empty text is refused and is not the try | `NOT_PROVER`, `PROVE_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `radar:hide` | `{ clientMsgId, battleId, roundNo, card }` | `RADAR` (08 §22). During `HIDING`, once: `card` 0..2 of your own deal from `round:start`. At `hideDeadlineAt` the server hides a random card for whoever has not | `NOT_HIDING`, `INVALID_CARD`, `ALREADY_HID`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `radar:guess` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `RADAR`. During `HUNTING`, received ≤ `huntDeadlineAt + latencyGrace`, while you have guesses left: a footballer, judged against every player with a full profile. The ack carries `data: { result: "FOUND" \| "READ" \| "NOT_IN_RECORDS", guessesLeft }`, only to the sender; `NOT_IN_RECORDS` spends no guess. The reading arrives as `radar:read` | `NOT_HUNTING`, `NO_GUESSES_LEFT`, `UNKNOWN_PLAYER`, `ALREADY_GUESSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `radar:scout` | `{ clientMsgId, battleId, roundNo }` | `RADAR`. During `HUNTING`, `scoutsPerBattle` (1) per battle: one tile of your hidden player, at random among the axes you have not hit. The ack carries `data: { axis, value }`, only to the sender | `NOT_HUNTING`, `NO_SCOUT_LEFT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `forged:forge` | `{ clientMsgId, battleId, roundNo, slotId, lie: { text } }` (slot `SC`, the score: `lie: { score: { home, away } }`, whole numbers 0..99; a starter swapped from the bench: `lie: { entityId }`, a bench player of the same line, else `WRONG_POSITION`) or `{ clientMsgId, battleId, roundNo, clean: true }` | `FORGED` (08 §26). During `FORGE`, once: change one name of the card going to your opponent (`slotId` from `forged:forge` S→C), or send it clean with the bluff tool (`toolsLeft.cleanBluff`). The lie is judged against the squad its rule allows (08 §26.3 step 2). The ack carries `data: { slotId, part, lie: EntityRef }` or `data: { clean: true }`, only to the sender | `NOT_FORGING`, `ALREADY_FORGED`, `NOT_FORGEABLE`, `CAPTAIN_CANNOT_BE_SWAPPED`, `LIE_NOT_IN_MATCH`, `LIE_IS_THE_TRUTH`, `NO_TOOL_LEFT`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `forged:lens` | `{ clientMsgId, battleId, roundNo }` | `FORGED`. During `INVESTIGATE`, before your verdict, once per battle: the ack carries `data: { part: "GOALS" \| "LINEUP" \| "CAPTAIN" \| "CLEAN" }`, only to the sender | `NOT_INVESTIGATING`, `ALREADY_ANSWERED`, `NO_TOOL_LEFT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `forged:accuse` | `{ clientMsgId, battleId, roundNo, slotId, truth: { text } }` (slot `SC`: `truth: { score: { home, away } }`) | `FORGED`. During `INVESTIGATE`, once: "this name is fake, the real one is …". Judged only at the reveal; the ack carries nothing about it | `NOT_INVESTIGATING`, `ALREADY_ANSWERED`, `UNKNOWN_SLOT`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `forged:clean` | `{ clientMsgId, battleId, roundNo }` | `FORGED`. During `INVESTIGATE`, once: "this card is clean" | `NOT_INVESTIGATING`, `ALREADY_ANSWERED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `exclusive:pick` | `{ clientMsgId, battleId, roundNo, list }` | `EXCLUSIVE` (08 §23), rooms only. The captain, during `PICKING`, ≤ `pickDeadlineAt + latencyGrace`: `list` 0..2 | `NOT_CAPTAIN`, `INVALID_LIST`, `PICK_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `exclusive:write` | `{ clientMsgId, battleId, roundNo, slot, answer: { text } }` | `EXCLUSIVE`. During `WRITING`, not locked: sets or replaces `slot` (0..`slots`−1; the `readSlot` only when it holds no read). Nothing is judged before the reveal. The ack carries `data: { entries: [{ slot, kind: "NAME" \| "READ", text, targetId? }] }`, the sender's own slots as typed | `NOT_WRITING`, `INVALID_SLOT`, `SLOT_IS_READ`, `LOCKED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `exclusive:clear` | `{ clientMsgId, battleId, roundNo, slot }` | `EXCLUSIVE`. During `WRITING`, not locked: empties `slot` (a read too). The ack carries `data: { entries }` | `NOT_WRITING`, `INVALID_SLOT`, `LOCKED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `exclusive:read` | `{ clientMsgId, battleId, roundNo, targetId, answer: { text } }` | `EXCLUSIVE`. During `WRITING`, not locked, `readsPerRound` (1): «قريتك», a guess at a name `targetId` wrote; it takes the `readSlot` (replacing a name there). `targetId` is another player still in the round. The ack carries `data: { entries }` | `NOT_WRITING`, `NO_READ_LEFT`, `INVALID_TARGET`, `LOCKED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `exclusive:lock` | `{ clientMsgId, battleId, roundNo }` | `EXCLUSIVE`. During `WRITING`: hand in early, cannot be undone. When everyone still in the round has locked, the reveal runs at once | `NOT_WRITING`, `LOCKED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `whoHolds:pick` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `WHO_HOLDS` (08 §24), rooms only. During `PICKING` (pre-match or re-pick): a famous footballer with all 6 radar facts who meets both conditions and was not used yet in this battle. Accepted ack carries `data: { card: { cardNo: null, entity, facts, conditions: [c0, c1] }, chooseDeadlineAt }` to the owner only. Checked in order: `PLAYER_NOT_FOUND`, `PLAYER_FACTS_INCOMPLETE`, `PLAYER_TOO_OBSCURE`, `PLAYER_MISSES_CONDITION` (ack carries `data: { conditions: [0\|1, …] }`), `PLAYER_TAKEN` | `PLAYER_NOT_FOUND`, `PLAYER_FACTS_INCOMPLETE`, `PLAYER_TOO_OBSCURE`, `PLAYER_MISSES_CONDITION`, `PLAYER_TAKEN`, `NOT_PICKING`, `PICK_WINDOW_CLOSED`, `EMPTY_ANSWER`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `whoHolds:show` | `{ clientMsgId, battleId, roundNo, condition: 0 \| 1 }` | `WHO_HOLDS`. During `CHOOSING`, within `chooseMs`: picks which condition shows face-up on your card; the other becomes the 7th face-down tile. Timeout shows the broader one (`auto: true`) | `NOT_CHOOSING`, `INVALID_CONDITION`, `CHOOSE_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `whoHolds:guess` | `{ clientMsgId, battleId, roundNo, targetId, cardNo, answer: { text } }` | `WHO_HOLDS`. During `PLAYING`, any active player except `targetId`, while not locked out. Judged against every player with a complete radar profile. Ack carries `data: { result: "RIGHT" \| "WRONG" \| "UNKNOWN_PLAYER", lockedUntil? }`. `HAND_LOCKED` rejection carries `data: { lockedUntil }` | `OWN_CARD`, `CARD_NOT_ON_TABLE`, `CARD_CHANGED`, `HAND_LOCKED`, `NOT_PLAYING`, `EMPTY_ANSWER`, `UNKNOWN_PARTICIPANT`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `whoHolds:end` | `{ clientMsgId, battleId, roundNo }` | `WHO_HOLDS`. Room host only: ends the open round (`endReason: "HOST_ENDED"`) | `NOT_ROOM_HOST`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `siege:move` | `{ clientMsgId, battleId, roundNo, cell: { row, col }, answer: { text } }` | `SIEGE` (08 §25). Sender's turn, received ≤ `turnDeadlineAt + latencyGrace`; `cell` must be an open orthogonal neighbour of the sender's piece. Checked in order without spending the turn: `NOT_YOUR_TURN`, `CELL_NOT_REACHABLE`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`. Judging result arrives as `siege:moved` or `siege:missed` | `NOT_YOUR_TURN`, `CELL_NOT_REACHABLE`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`, `ROUND_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `hex:answer` | `{ clientMsgId, battleId, roundNo, answer: { text } }` | `HEX`. Anyone not locked out, while a race is on. The typed text must start with the cell's letter in the sender's language: a right name with another first letter is refused `WRONG_LETTER` (no lockout) | `NOT_RACING`, `LOCKED_OUT`, `WRONG_LETTER`, `EMPTY_ANSWER`, `ANSWER_WINDOW_CLOSED`, `NOT_ACTIVE_SOCKET` |
| `battle:resync` | `{ clientMsgId, battleId, lastSeq }` | Participant | `NOT_PARTICIPANT` (ack carries the snapshot) |
| `battle:forfeit` | `{ clientMsgId, battleId }` | Participant; battle not finished. The participant leaves for good: last placement (DEC-33) | `NOT_PARTICIPANT`, `INVALID_STATE` |
| `auth:refresh` | `{ token }` | — | `UNAUTHENTICATED` |

Duplicate `clientMsgId` for the same user + battle → the stored ack is returned again; no state change. Unknown events are ignored and counted in metrics.

## 4. Server → client events

### 4.1 Matchmaking

| Type | Data | When |
|---|---|---|
| `matchmaking:queued` | `{ ticketId, queuedAt, botFallbackAt? }` | After join. `botFallbackAt` is present when bots are enabled (DEC-39) |
| `matchmaking:timeout` | `{}` | Only when bots are disabled: queue timeout (config) |

A match (human or bot) is announced with `battle:found`.

### 4.2 Private room lobby

| Type | Data | When |
|---|---|---|
| `room:updated` | `{ room: BattleRoomSnapshot }` | Any lobby change: join, leave, removal, host transfer, back to `LOBBY` after a battle |
| `room:removed` | `{ roomId }` | Sent to the removed user only; their sockets leave the channel |
| `room:closed` | `{ roomId, reason: "HOST_CLOSED" \| "EMPTY" \| "IDLE" }` | Room closed |
| `room:invite` | `{ invite: RoomInvite }` (`API.md`) | **P8e (built 2026-11-27, 03 §3.6):** to the invitee's sockets, in the room envelope (`roomId`, `version`, `serverTime`), when a friend invites them; the app shows a banner. Accepting is the REST join with `invite.code` |
| `room:invite-cancelled` | `{ inviteId }` | **P8e (built):** to the invitee, when the invite expires or its room closes or starts a battle; the banner disappears |

When the host starts the room, members receive `battle:found` with `mode: "ROOM"`.

### 4.3 Battle

| Type | Data | When |
|---|---|---|
| `battle:found` | `{ battleId, gameType, mode: "MATCHMAKING" \| "ROOM", roomId?, players: BattlePlayer[], youParticipantId, config, readyDeadlineAt }` | Participants formed. `config` is the game type's public config (round count, timers, attempts) and `answerMaxLength`, the longest text an answer may have. The client joins the battle channel automatically |
| `battle:cancelled` | `{ reason: "READY_TIMEOUT" \| "PLAYER_LEFT" \| "SERVER" }` | Before start: fewer than 2 participants ready, or a player forfeited or did not come back before the start |
| `battle:started` | `{ startedAt, players: BattlePlayer[] }` | Start. `players` excludes anyone dropped for not being ready |
| `battle:hold` | `{ nextRoundNo, deadlineAt, readyParticipantIds }` | 08 §2.5: the battle waits between rounds or segments until everyone sent `battle:continue`, or until `deadlineAt`. Sent when the hold opens and each time someone is ready; the next `round:start`, `segment:start` or first-mover event ends it |
| `battle:rps-start` | `{ attempt, pickDeadlineAt }` | First-mover phase (08 §9.1): a new rock-paper-scissors attempt. No event ever says who has already picked |
| `battle:rps-result` | `{ attempt, picks: [{ participantId, choice, auto: boolean }], winnerId: string \| null, decidedBy: "RPS" \| "DRAW" \| null }` | Both picks revealed together. `winnerId` null means a tie and another attempt follows; after `rps.maxReplays` ties the server draws the winner (`decidedBy: "DRAW"`). `auto` marks a pick the server made for a player who did not pick in time |
| `round:start` | Reveal and buzz: `{ roundNo, gameType, answerKind, stepCount, category? }`. Grid: `{ roundNo, gameType, rows: GridCriterion[3], cols: GridCriterion[3], firstTurnParticipantId }`. Mines: `{ roundNo, gameType, criteria: MinesCriterion[2], answerCount, minesPerPlayer, hearts, buryDeadlineAt, firstTurnParticipantId }`, where `MinesCriterion` is a `GridCriterion` or `{ kind: "DECADE", fromYear }`. Auction: `{ roundNo, gameType, lists: [{ title, answerCount }×3], pickerParticipantId, pickDeadlineAt }`, the title in the viewer's language. Vault: `{ roundNo, gameType, questions: string[], slotCount, roundDeadlineAt, firstLeakAt: string \| null }`, each question in the viewer's language (never its answer). Hex: `{ roundNo, gameType, size, board: string[], sides: { [participantId]: "WEST_EAST" \| "NORTH_SOUTH" }, firstPickerParticipantId, pickDeadlineAt, clearsLeft: { [participantId]: number } }`, each cell's letter in the viewer's language. Lineup: `{ roundNo, gameType, title, matchLine?, team?: LineupTeam, opponent?: LineupTeam, slots: [{ slot, line: "GK" \| "DEF" \| "MID" \| "FWD", role: string \| null, captain }×11], shown: EntityRef[3], pointValues: { correct, captain, accuseRight, accuseWrong }, roundDeadlineAt, hintsAt: string \| null }`, the title in the viewer's language; `LineupTeam` = `{ name, logoUrl: string \| null }` and `matchLine` (stage, competition, score, without the teams) are in the viewer's language too, sent when the content has them (08 §14.4); `pointValues` is what each move is worth (`accuseWrong` is negative), so the app keeps no copy of the scoring rules; never a slot's player or shirt number. One-two: `{ roundNo, gameType, seed: EntityRef, passerId }`, then `oneTwo:offer`. Bridge: `{ roundNo, gameType, size, clubs: EntityRef[size × size], lines: [{ line, from, to }], firstPickerId, goalsSince }`, clubs row by row, `from` and `to` index `clubs`, `goalsSince` the first season of the goals behind the answers (e.g. `2012-13`, shown on the board, DEC-85); then `bridge:turn`. Thread: `{ roundNo, gameType, roomCount, room: { room: 0, question, jumping: false, hop, hintAt }, roundDeadlineAt, jumpsLeft }`, the same room 0 for both players, the question in the viewer's language; never an answer. Imposter: `{ roundNo, gameType, order: participantId[], clueRounds, maxClueLength, isImposter, secret?: EntityRef }`: `secret` to everyone but the imposter, `isImposter: true` only in the imposter's copy; then `imposter:turn`. High press: `{ roundNo, gameType, base: PressCard, pots: number[], pot, maxDepth, claimMinDepth, claimsLeft: { [participantId]: number }, burned: EntityRef[], firstTurnParticipantId }`: `pots[i]` is the pot at depth i + 1 (`pot` = `pots[0]`), `burned` the players named in proofs earlier in this battle; then `press:turn`. Radar: `{ roundNo, gameType, cards: RadarCard[3], axes: string[], maxGuesses, scoutsLeft, hideDeadlineAt }`, `cards` being each viewer's own deal (`RadarCard` = `{ entity: EntityRef, facts: [{ axis, value }] }`, values in the viewer's language); then `radar:hidden` and `radar:hunt`. Exclusive: `{ roundNo, gameType, captainId, order: participantId[], lists: [{ title, answerCount }×3], pickDeadlineAt }`; then `exclusive:picked`. Forged: `{ roundNo, gameType, toolsLeft: { cleanBluff, lens }, pointValues: { foundAndNamed, foundOnly, fooled, cleanCalled } }`, each viewer's own tools; then private `forged:forge`. Who holds: `{ roundNo: 1, gameType: "WHO_HOLDS", phase: "PICKING", hostParticipantId, pickDeadlineAt, flipMs, starAt, wrongLockMs, seats: [{ participantId, state }] }`; then private `whoHolds:conditions` per seatWho holds: `{ roundNo: 1, gameType: "WHO_HOLDS", phase: "PICKING", hostParticipantId, pickDeadlineAt, flipMs, starAt, wrongLockMs, seats: [{ participantId, state }] }`; then private `whoHolds:conditions` per seat. Siege: `{ roundNo, gameType: "SIEGE", board: { size, cells: [{ club: { id, name }, kind, title, threshold? }] }, positions: { [participantId]: { row, col } }, firstMoverId }` (names and titles in the viewer's language); then `siege:turn` | Each round. Never contains unrevealed steps or accepted answers |
| `round:clue` | `{ roundNo, index, clue: string, nextClueAt: string \| null, pointsIfCorrect: number }` | Reveal and buzz: step `index` (1-based) revealed, text in the viewer's locale. `nextClueAt` is null after the last step (final window). `pointsIfCorrect`: what a correct answer scores now, computed by the server from the hidden `points` rules (08 §3.1), so the app shows what waiting costs without knowing the formula |
| `round:buzzed` | `{ roundNo, participantId, answerDeadlineAt }` | A buzz was accepted; the reveal is paused |
| `round:wrong` | `{ roundNo, participantId, answer?: EntityRef \| { number } \| { text }, timedOut: boolean }` | The buzz holder answered wrong or ran out of time and is locked out. `answer` is present only when `showWrongAnswers` is on (DEC-60): matched entities show `EntityRef`, numbers show `{ number }`, and unmatched typed guesses show `{ text }` |
| `round:resumed` | `{ roundNo, nextClueAt: string \| null }` | Reveal continues after a wrong answer (or the final window continues) |
| `grid:turn` | `{ roundNo, participantId, turnDeadlineAt, attemptsLeft }` | Grid: whose turn it is |
| `grid:claimed` | `{ roundNo, cell, participantId, player: EntityRef }` | Grid: a correct answer took the cell |
| `grid:missed` | `{ roundNo, cell, participantId, answer?: EntityRef, timedOut: boolean, skipped: boolean }` | Grid: a wrong answer, a timeout or a skip. `answer` only when `showWrongAnswers` is on |
| `mines:turn` | `{ roundNo, participantId, turnNo, turnDeadlineAt, yourMines? }` | Mines: whose turn it is. The first one (`turnNo: 1`) ends `BURYING` and carries `yourMines: [{ player: EntityRef, auto, exploded }]`, each viewer's own mines only |
| `mines:answered` | `{ roundNo, participantId, outcome: "SAFE" \| "MINE" \| "WRONG" \| "REPEATED" \| "OWN_MINE" \| "TIMEOUT", player?: EntityRef, buriedBy?: string, hearts: [{ participantId, hearts }], answersLeft, minesLeft: [{ participantId, minesLeft }] }` | Mines: a judged answer or a timeout. `player` for `SAFE`, `MINE`, `REPEATED`, and for `WRONG` only when `showWrongAnswers` is on; never for `OWN_MINE`. `buriedBy` for `MINE` |
| `mines:scanned` | `{ roundNo, participantId, turnDeadlineAt, result?: "MINE" \| "CLEAR" }` | Mines: the detector was used. `result` only in the scanner's copy |
| `auction:picked` | `{ roundNo, list, title, answerCount, auto }` | Auction: the list for this round |
| `auction:turn` | `{ roundNo, participantId, currentBid: number \| null, currentBidderId: string \| null, turnDeadlineAt }` | Auction: whose bidding turn |
| `auction:bid` | `{ roundNo, participantId, amount, allIn }` | Auction: a bid |
| `auction:proof` | `{ roundNo, proverParticipantId, amount, maxWrong, proofDeadlineAt, reason: "CALL" \| "ALL_IN" \| "TIMEOUT" }` | Auction: the proof starts |
| `auction:answered` | `{ roundNo, participantId, phase: "PROOF" \| "STEAL", outcome: "CORRECT" \| "WRONG" \| "REPEATED", player?: EntityRef, found, strikes }` | Auction: a judged name. `player` for `CORRECT` and `REPEATED`, and for `WRONG` only when `showWrongAnswers` is on |
| `auction:steal` | `{ roundNo, stealerParticipantId, names, stealDeadlineAt }` | Auction: the prover busted; the other player may steal |
| `hex:turn` | `{ roundNo, participantId, pickDeadlineAt }` | Hex: whose pick |
| `hex:race` | `{ roundNo, cell, pickedBy, auto, cleared, question, letter, answerDeadlineAt }` | Hex: both players race on the cell's question; `question` and `letter` in the viewer's language. `cleared`: the cell was the opponent's and is open again |
| `hex:answered` | `{ roundNo, participantId, player?: EntityRef, lockedUntil }` | Hex: a wrong name locks that player out of this race. `player` only when `showWrongAnswers` is on |
| `hex:claimed` | `{ roundNo, cell, participantId, player: EntityRef, rightNames: EntityRef[] }` | Hex: a right name took the cell. `rightNames`: up to 5 other right names for the viewer's letter |
| `lineup:placed` | `{ roundNo, slot, player: EntityRef, participantId: string \| null, points: { [participantId]: number } }` | Lineup: a name went on the board. `participantId` is null for the real shown names placed after the fake was unmasked. `points` is this round's total per participant after the move (the same as the snapshot's `points`), so the app shows it and never adds points up |
| `lineup:wrong` | `{ roundNo, participantId, player?: EntityRef }` | Lineup: a wrong name; that player is locked out (the ack says until when). `player` (whom the text matched) only when `showWrongAnswers` is on; the typed text is never sent |
| `lineup:accused` | `{ roundNo, participantId, right, player?: EntityRef, points: { [participantId]: number } }` | Lineup: a shown name was typed. `player` (the fake) only when `right`; a wrong accusation does not say which shown name is real. `points` as in `lineup:placed` |
| `lineup:hint` | `{ roundNo, letters: [{ slot, letter }] }` | Lineup: the first letter of each empty slot's player, in the viewer's language |
| `oneTwo:offer` | `{ roundNo, ball: EntityRef, passerId, passTypes: string[], pickDeadlineAt }` | One-two: the pass types the passer may pick for the next pass (up to `offerCount`); the answer counts are never sent (DEC-81). At the deadline the server picks one at random |
| `oneTwo:passed` | `{ roundNo, passType, receiverId, answerDeadlineAt, random }` | One-two: the pass was made; `random` when the server picked it |
| `oneTwo:returned` | `{ roundNo, entity: EntityRef, passType, evidence, participantId }` | One-two: a right, unburned answer. It is the next ball and `participantId` passes next. `evidence`: the match that makes the link true, in the viewer's language |
| `oneTwo:missed` | `{ roundNo, participantId, reason: "WRONG" \| "BURNED" \| "TIME_UP", entity?: EntityRef }` | One-two: the receiver lost the rally. `entity` (what the text matched) for `BURNED`, and for `WRONG` only when `showWrongAnswers` is on; the typed text is never sent |
| `bridge:turn` | `{ roundNo, participantId, pickDeadlineAt }` | Bridge: who picks the next line. At the deadline the server picks a random open line |
| `bridge:question` | `{ roundNo, line, clubs: EntityRef[2], auto, answerDeadlineAt }` | Bridge: the picked line and its two clubs; `auto` when the server picked it. The answer count is never sent |
| `bridge:drawn` | `{ roundNo, line, participantId, right, result: "RIGHT" \| "WRONG" \| "USED" \| "TIME_UP", scorer?: EntityRef, evidence?: string[2], entity?: EntityRef, squares: [{ square, ownerId: string \| null }], scores: { [participantId]: number } }` | Bridge: the line is drawn, in the player's name when `right`, grey otherwise. `scorer` and `evidence` (the two matches, one per club, in the viewer's language) only when right. `entity` (what the text matched) for `USED`, and for `WRONG` only when `showWrongAnswers` is on: a known player who is not linked, which the app shows as "not in our records" because the goals start at `goalsSince` (DEC-85). `squares` lists the squares this line closed (row by row over `(size − 1)²`) and who got them (null: nobody, under `wrongLine: GREY_GIVES_NOTHING`). After a right line that closed a square the same player picks again |
| `thread:progress` | `{ roundNo, participantId, room, jumped, question? }` | Thread: a right answer moved `participantId` to `room` (0-based; `roomCount` means they finished); `jumped` after a right jump. Only the mover gets `question`: their new room `{ room, question, jumping, hop, hintAt }`. The opponent sees the room number only |
| `thread:locked` | `{ roundNo, participantId, lockedUntil, entity?, question? }` | Thread: a wrong answer; `participantId` may answer again at `lockedUntil`. `entity` (what the text matched) only when `showWrongAnswers` is on (off by default, DEC-86). Only the locked player gets `question`, the room now on their screen: after a wrong jump answer, the room's own question with the room's own hint |
| `thread:jumped` | `{ roundNo, participantId, room, question? }` | Thread: `participantId` asked for the jump question of `room`. Only the jumper gets `question`: `{ room, question, jumping: true, hop, hintAt }`, the jump question with its own hint clock (20 s from now) and no letter |
| `thread:hint` | `{ roundNo, participantId, room, letter? }` | Thread: `participantId` was stuck `hint.afterMs` on the question on their screen; only they get `letter`, the first letter of that question's answer (the next room's while jumping), in their language |
| `imposter:turn` | `{ roundNo, participantId, clueRound, clueDeadlineAt }` | Imposter: whose clue it is (`clueRound` 1-based). Players who left are skipped |
| `imposter:clue` | `{ roundNo, participantId, clueRound, text: string \| null }` | Imposter: a clue, to everyone; `null` when the turn was missed |
| `imposter:vote-open` | `{ roundNo, voteDeadlineAt }` | Imposter: the clues are over, vote now |
| `imposter:voted` | `{ roundNo, participantId }` | Imposter: that `participantId` voted, never for whom; once per voter |
| `imposter:revealed` | `{ roundNo, imposterId, votes: { [voterId]: participantId \| null }, caught, guessDeadlineAt? }` | Imposter: the vote is over. `caught` when the imposter alone had the most votes (a tie is no catch, DEC-58); then `guessDeadlineAt` for the last guess |
| `press:turn` | `{ roundNo, participantId, depth, pot, canStack, canChallenge, canClaim, turnDeadlineAt, cards?: PressCard[] }` | High press: whose turn it is. `cards` (up to `cardsPerTurn`, shuffled, never their tier or how many players fit) only in the copy of `participantId`; a resync gets the same cards back. `canStack` is false at `maxDepth` or when no card can narrow the stack (max pressure: challenge or claim). At the deadline the other player wins the pot (`TURN_TIMEOUT`) |
| `press:stacked` | `{ roundNo, participantId, card: PressCard, depth, pot }` | High press: a card joined the stack and the pot rose to `pot` |
| `press:prove-started` | `{ roundNo, kind: "CHALLENGE" \| "CLAIM", callerId, proverId, pot, proveDeadlineAt }` | High press: `CHALLENGE`, the last stacker proves; `CLAIM`, the caller proves. Nobody else acts until the proof |
| `radar:hidden` | `{ roundNo, participantId, auto }` | Radar: that player has hidden a card (never which); `auto` when the server hid it at the deadline |
| `radar:hunt` | `{ roundNo, huntDeadlineAt, maxGuesses, hidden: RadarCard }` | Radar: both have hidden; the hunt starts for both. `hidden` is, in each viewer's copy, the card that viewer hid for the opponent |
| `radar:read` | `{ roundNo, participantId, guessNo, tiles: [{ axis, state: "HIT" \| "NEAR" \| "MISS", arrow?: "UP" \| "DOWN", value? }], entity?: EntityRef }` | Radar: a reading. The guesser's copy has `entity` (the guessed player) and each tile's `arrow` and `value` (the guessed player's value: `{ label }` or `{ number }`); every other copy has only `state` per tile (`rivalReading: COLOURS`), or no `tiles` at all with `rivalReading: COUNT`. A `FOUND` guess sends no reading: `round:result` follows |
| `forged:forge` | `{ roundNo, card: ForgedCard, forgeableSlotIds: string[], forgeDeadlineAt }` | Forged, private to each player: the **true** card going to the opponent (`ForgedCard` = `{ title, date, home: EntityRef, away: EntityRef, homeLogoUrl?: string \| null, awayLogoUrl?: string \| null, score, goals: [{ minute, team, scorer: EntityRef, assist: EntityRef \| null, penalty, ownGoal }], lineups: { home: { starters: [{ slotId, player: EntityRef, shirtNumber, line, captain }] (4, one per line: GK, DEF, MID, FWD), bench: EntityRef[] }, away } }`, names in the viewer's language; the starters who are not shown stay on the server). Slot ids as 08 §26.2 |
| `forged:progress` | `{ roundNo, phase: "FORGE" \| "INVESTIGATE", doneParticipantIds: string[] }` | Forged: who is done in this phase (never what they did) |
| `forged:investigate` | `{ roundNo, card: ForgedCard, investigateDeadlineAt }` | Forged, private: the card the opponent forged for you; the lie is in place and nothing marks it |
| `exclusive:picked` | `{ roundNo, list, title, answerCount, auto, slots, readSlot, readsPerRound, writeDeadlineAt }` | Exclusive: the captain's list (`auto` when the server picked it at the deadline); writing starts for everyone |
| `exclusive:progress` | `{ roundNo, participantId, filled, locked }` | Exclusive: counts only, never what was written or whether it is right |
| `whoHolds:conditions` | `{ roundNo, conditions: [c0, c1], broader: 0 \| 1, deadlineAt, repick }` | **Owner only** (per-participant `seq`, ADR-0038): the two conditions for this seat to pick a footballer (`c = { id, kind, label }` in the viewer's language), `broader` (default on timeout), pick deadline, and whether this is a mid-match re-pick |
| `whoHolds:seat` | `{ roundNo, participantId, state: "PICKING" \| "CHOOSING" \| "READY" \| "ON_TABLE" }` | Who holds: a seat's public state changed |
| `whoHolds:card` | `{ roundNo, participantId, cardNo, shown, tiles: [{ axis, open: false }×7], auto, entity?, hidden? }` | Who holds: a card went onto the table (or became ready). Non-owners get face-down tiles without values; the owner's copy adds `entity`, every tile's `value`, and `hidden` (the 2nd condition) |
| `whoHolds:started` | `{ roundNo, nextFlipAt }` | Who holds: everyone is ready; phase becomes `PLAYING` and the flip ticker starts |
| `whoHolds:flip` | `{ roundNo, participantId, cardNo, tile, axis, value, nextFlipAt }` | Who holds: one face-down tile (`tile` 0..6) on `participantId`'s card flipped open for everyone, with its localized `value` |
| `whoHolds:named` | `{ roundNo, guesserId, participantId, cardNo, entity, openTiles, points: { [id]: n }, counts: { [id]: n } }` | Who holds: `guesserId` named `participantId`'s card (`+3`), card revealed; `participantId` begins re-picking |
| `whoHolds:missed` | `{ roundNo, guesserId, participantId, cardNo }` | Who holds: `guesserId` guessed a wrong known player (hand locked `wrongLockMs`); never carries the typed text (`showWrongGuesses: false`, DEC-97) |
| `whoHolds:survived` | `{ roundNo, participantId, cardNo, entity, points: { [id]: n }, counts: { [id]: n } }` | Who holds: all 7 tiles opened and `survivalGraceMs` passed unnamed (`+2`), card revealed; owner re-picks |
| `whoHolds:star` | `{ roundNo, participantId, stars: { [id]: n }, counts: { [id]: n } }` | Who holds: `participantId` reached `starAt` and earned a star (★); every player's count resets to 0 while cards stay on the table |
| `whoHolds:left` | `{ roundNo, participantId, cardNo?, entity? }` | Who holds: a player left the room; their active table card leaves and is revealed (no points) |
| `siege:turn` | `{ roundNo, turnNo, participantId, turnDeadlineAt, reachable: { row, col }[] }` | Siege: whose turn it is and their open orthogonal neighbours (`reachable`) |
| `siege:moved` | `{ roundNo, turnNo, participantId, from: { row, col }, to: { row, col }, answer: EntityRef }` | Siege: a right, unused player moved `participantId` from `from` to `to` and closed `from` in their colour |
| `siege:missed` | `{ roundNo, turnNo, participantId, cell: { row, col }, reason: "WRONG" \| "PLAYER_ALREADY_USED" \| "TIMEOUT", text?, usedName? }` | Siege: the mover stayed and `cell` closed (burnt, `closedBy: null`). `usedName` is shown for `PLAYER_ALREADY_USED`; `text` for `WRONG` only when `showWrongAnswers` is on (DEC-60) |
| `hex:expired` | `{ roundNo, cell, rightNames: EntityRef[] }` | Hex: nobody answered in time; the cell stays open with its next question |
| `vault:tried` | `{ roundNo, participantId, tries }` | Vault: a player's wrong try. Only the count: never the tried answers, never their lockout (08 §12.2) |
| `vault:leak` | `{ roundNo, position, answer, nextLeakAt: string \| null }` | Vault: a slot's numeric answer revealed to everyone (`position` 0-based); `nextLeakAt` is null after the last leak |
| `round:result` | `{ roundNo, questionId, winnerParticipantIds: string[], reveal, points: [{ participantId, points }], scores: [{ participantId, score }] }` | Round closed. `questionId` is what a player sends to `POST /v1/questions/{questionId}/reports` (`08` §5.7); it is never sent before the round ends. `winnerParticipantIds` holds the round winner (the correct answerer, or the grid line owner); it is empty when nobody won or the grid was a draw. `reveal`: reveal and buzz: `{ steps: string[], answer: EntityRef \| { number }, playerAnswers?: Record<participantId, EntityRef \| { number } \| { text }>, explanation? }`; grid: `{ line?: cell[3], sampleAnswers: [{ cell, player: EntityRef }] }`; mines: `{ reason: "LAST_HEART" \| "NO_SAFE_ANSWERS" \| "MAX_TURNS" \| "FORFEIT", mines: [{ participantId, mines: [{ player: EntityRef, exploded, auto }] }], sampleAnswers: EntityRef[] }`; auction: `{ list, outcome: "PROVED" \| "STOLEN" \| "BUST" \| "FORFEIT", bid, answers: [{ player: EntityRef, saidBy?: string }] }`; vault: `{ code: number[], outcome: "OPENED" \| "NOBODY", openedBy?, answers: [{ position, answer }] }`; hex: `{ outcome: "CONNECTED" \| "MAX_PICKS" \| "FORFEIT", path?: cell[], owners: (participantId \| null)[] }`; lineup: `{ title, matchLine?, team?, opponent?, pointValues, slots: [{ slot, line, role, captain, player: EntityRef, shirtNumber, placedBy: string \| null }×11], fake: { player: EntityRef, reason: "BENCH", unmaskedBy: string \| null } }` (the title, `pointValues` and slot details again, so a player who reconnects after the round sees the real formation), where `winnerParticipantIds` holds the player with the most points this round (empty on a tie); one-two: `{ seed: EntityRef, chain: [{ entity: EntityRef, passType, returnedBy, evidence }], endReason: "MISSED" \| "DEAD_END" \| "MAX_PASSES" \| "FORFEIT", missed: { participantId, reason, passType } \| null, examples: EntityRef[] }`, where `examples` holds up to 3 right answers nobody named after a miss; bridge: `{ lines: [{ line, drawnBy: string \| null, right: boolean \| null, scorer?: EntityRef, examples: EntityRef[] }], squares: (string \| null)[] }`, where `examples` holds up to 3 scorers nobody named on that line; thread: `{ rooms: [{ room, hop, question, answer: EntityRef }], reached: { [participantId]: room } }`; imposter: `{ secret: EntityRef, imposterId, votes, caught, guess: { right, entity? } \| null, clues: [{ participantId, clueRound, text \| null }] }`, where `entity` (the secret) only for a right guess: a wrong guess shows nothing of what was typed, and `winnerParticipantIds` holds the imposter when not caught or after a right guess; high press: `{ outcome: "PROVEN" \| "FAILED_PROOF" \| "TURN_TIMEOUT" \| "FORFEIT", stack: [{ card: PressCard, addedBy: string \| null }], pot, proof: { kind, callerId, proverId, result: "RIGHT" \| "WRONG" \| "BURNED" \| "TIME_UP", entity?: EntityRef } \| null, checks: [{ cardId, fits, evidence?: string }], examples: EntityRef[] }`, where `addedBy` is null for the base card; radar: `{ outcome: "FOUND" \| "NOBODY_FOUND" \| "FORFEIT", finderId?, hidden: [{ hiderId, entity: EntityRef }], readings: [{ participantId, guesses: [{ entity: EntityRef, tiles }] }], bestHits: { [participantId]: number } }`, every reading now in full for everyone; exclusive: `{ list, title, rows: [{ kind: "EXCLUSIVE" \| "CLASH" \| "BURNED" \| "WRONG" \| "READ_HIT" \| "READ_MISS", entity?: EntityRef, participantIds: string[], targetId?, points: { [participantId]: number } }], unsaid: EntityRef[], nextRoundAt }`, `rows` in the order the app plays them (08 §23.1 step 4); a `WRONG` row has `entity` only when `showWrongAnswers` is on, never the typed text; `entity` is the player the text matched (always for `RIGHT` and `BURNED`, for `WRONG` only when `showWrongAnswers` is on; the typed text is never sent); `checks` has one entry per stack card for `entity`, with its evidence in the viewer's language when it fits (a ✗ for a known player is shown as "not in our records", 08 §20.3); `examples` up to `revealExamples` best-known eligible players who fit and were not burned; `winnerParticipantIds` holds the pot winner and `points` the pot. Forged: `{ cards: [{ investigatorId, forgerId, card: ForgedCard (the true card), forged: { slotId, part, lie: EntityRef } \| null (null: the clean bluff), auto, verdict: { kind: "ACCUSE" \| "CLEAN" \| "NONE", slotId?, truth?: EntityRef \| null }, outcome: "FOUND_AND_NAMED" \| "FOUND_ONLY" \| "FOOLED" \| "CLEAN_CALLED", points: { [participantId]: number } }] }`, where `truth` is the player the typed name matched, or null; `winnerParticipantIds` holds the player with more points this round. Who holds: `{ roundNo: 1, endReason: "HOST_ENDED" \| "TIME_UP" \| "TOO_FEW_PLAYERS", reveal: { cards: [{ participantId, cardNo, entity, shown, hidden }], players: [{ participantId, stars, count, named, survived }], fastestCatch: { guesserId, participantId, entity, openTiles } \| null }, scores }`Who holds: `{ roundNo: 1, endReason: "HOST_ENDED" \| "TIME_UP" \| "TOO_FEW_PLAYERS", reveal: { cards: [{ participantId, cardNo, entity, shown, hidden }], players: [{ participantId, stars, count, named, survived }], fastestCatch: { guesserId, participantId, entity, openTiles } \| null }, scores }`. Siege: `{ outcome: "TRAPPED" \| "MAX_TURNS" \| "FORFEIT", trappedId?, board: { closedBy: (participantId \| null \| "OPEN")[] }, paths: { [participantId]: { row, col }[] }, answers?: { [cellIndex]: string[] } }`, where `answers` carries up to `revealAnswersPerCell` right names in the viewer's language for each burnt cell when `revealAnswersAtEnd` is on |
| `player:disconnected` | `{ participantId, graceUntil }` | A human's last socket dropped |
| `player:reconnected` | `{ participantId }` | |
| `player:forfeited` | `{ participantId, reason: "GRACE_EXPIRED" \| "FORFEIT" \| "NOT_READY" }` | Participant out of the battle |
| `battle:completed` | `{ endReason: "COMPLETED" \| "FORFEIT" \| "ABANDONED", you?: { placement, outcome: "WIN" \| "LOSS" \| "DRAW", score, points }, placements: [{ participantId, placement, score }], pointsPending: boolean }` | End. Those who left are placed after everyone still in, as losses. `ABANDONED` (no human left) has no placements. `you.points` is what this battle adds to your `BATTLES` leaderboards (`08` §6.1); it reaches them asynchronously, so `pointsPending` is true when it is above 0 (always false vs a bot or in a room, DEC-41) |
| `battle:snapshot` | `{ status, gameType, mode, players, firstMover?, currentRound?: { roundNo, phase, revealedClues \| board, pointsIfCorrect?, buzzHolder?, lockedOut[], deadlines }, rounds: [...results so far], scores, seq }` | Reply to resync and on reconnect. Contains only what was already revealed. `status` is `PICKING_FIRST` during rock-paper-scissors; then `firstMover` is `{ attempt, pickDeadlineAt, youPicked, attempts }` (finished attempts only, never the other player's current pick), and `{ participantId }` once decided. For `MINES`, `currentRound` holds `criteria`, `answerCount`, `phase` (`BURYING` \| `TURNS` \| `CLOSED`), `buryDeadlineAt`, `yourMines`, `wrongTriesLeft`, `exploded: [{ buriedBy, player }]`, `said: [{ participantId, outcome, player? }]`, `hearts`, `answersLeft`, `minesLeft`, `turnOf`, `turnNo`, `detectorUsesLeft` and `deadlines.turnDeadlineAt` (08 §10.7); never another player's live mines. For `AUCTION`, `currentRound` holds `lists`, `phase` (`PICKING` \| `BIDDING` \| `PROVING` \| `STEALING` \| `CLOSED`), `picker`, `pickedList`, `bids`, `turnOf`, `prover`, `amount`, `allIn`, `maxWrong`, `found: [{ player, saidBy }]`, `strikes`, `stealer` and the current phase's deadline (08 §11.7). For `VAULT`, `currentRound` holds `questions`, `slotCount`, `leaked: [{ position, answer }]`, `tries` (per participant), the viewer's own `lockedUntil`, `roundDeadlineAt` and `nextLeakAt` (08 §12.7). For `HEX`, `currentRound` holds `size`, `board` (letters in the viewer's language), `owners`, `sides`, `phase` (`PICKING` \| `RACING` \| `CLOSED`), `turnOf`, `racingCell` with its `question` and `letter`, `lockedUntil` per participant, `clearsLeft`, `picks` and `deadline` (08 §13.8). For `LINEUP`, `currentRound` holds `title`, `matchLine`, `team` and `opponent` (when the content has them), `slots` (each with `placed: { player, participantId } \| null`), `shown`, `fake: { player, unmaskedBy } \| null`, `hints` (letters of the empty slots once out), the viewer's own `lockedUntil` and `accusationUsed`, `points` (this round, per participant), `pointValues` (as in `round:start`), `roundDeadlineAt` and `hintsAt` (08 §14.7) For `BRIDGE`, `currentRound` holds `size`, `clubs`, `goalsSince`, `lines` (each with `drawnBy`, `right`, and `scorer` and `evidence` when right), `squares`, `turnId`, `phase` (`PICKING` \| `ANSWERING` \| `CLOSED`), the picked `line`, `deadline` and `points` For `THREAD`, `currentRound` holds `roomCount`, your `room` (`{ room, question, jumping, hop, hintAt, letter? }`, null once you finished), `jumpsLeft`, `lockedUntil`, `rooms` (every player's room number), `roundDeadlineAt` and `phase`. For `IMPOSTER`, `currentRound` holds `order`, `clueRounds`, `maxClueLength`, `phase` (`CLUES` \| `VOTING` \| `GUESSING` \| `CLOSED`), `isImposter`, `secret` (never to the imposter), `turn`, `clues`, `voted` (who voted), your own `myVote`, `voteDeadlineAt`, and after the reveal `imposterId`, `votes`, `caught` and `guessDeadlineAt`. For `HIGH_PRESS`, `currentRound` holds `base`, `stack: [{ card, addedBy }]`, `depth`, `pots`, `pot`, `phase` (`TURN` \| `PROVING` \| `CLOSED`), `turnOf`, `canStack`, `canChallenge`, `canClaim`, your own dealt `cards` when it is your turn (the same as in `press:turn`), `claimsLeft`, `burned`, `proof: { kind, callerId, proverId } \| null`, `deadline` and `points` (08 §20.6); never another player's dealt cards For `RADAR`, `currentRound` is `{ roundNo, phase: "HIDING" \| "HUNTING" \| "CLOSED", hideDeadlineAt, huntDeadlineAt (null until the hunt), cards: RadarCard[] (the viewer's own deal), hidden: RadarCard \| null (the card the viewer hid), hiddenBy: participantId[], readings: [{ participantId, guesses: [{ participantId, guessNo, entity?, tiles }] }], guessesLeft, maxGuesses, scoutsLeft, scout: { axis, value } \| null, points }`; `readings` holds the viewer's own guesses in full (`entity`, each tile's `arrow` and `value`) and the opponent's as colours only (tiles with `axis` and `state`, no `entity`), and `readings` is empty while `HIDING` (08 §22.5). For `EXCLUSIVE`, `currentRound` is `{ roundNo, phase: "PICKING" \| "WRITING" \| "REVEALING", captainId, order, lists?, pickDeadlineAt?, list?, title?, answerCount?, auto?, slots?, readSlot?, readsPerRound?, writeDeadlineAt?, progress: [{ participantId, filled, locked }], entries: [{ slot, kind: "NAME" \| "READ", text, targetId? }], reveal? }`: `lists` and `pickDeadlineAt` while `PICKING`; after the pick, the fields of `exclusive:picked` flat on `currentRound` (`list` … `writeDeadlineAt`); `entries` are the viewer's own, as typed; `reveal` is the `round:result` reveal during `REVEALING` (08 §23.5). For `WHO_HOLDS`, `currentRound` is `{ roundNo: 1, phase: "PICKING" \| "PLAYING" \| "ENDED", hostParticipantId, pickDeadlineAt, chooseDeadlineAt, repickDeadlineAt, nextFlipAt, lockedUntil, endsAt, flipMs, starAt, wrongLockMs, seats: [{ participantId, state, stars, count }], cards: [{ participantId, cardNo, shown, tiles }], myCard: { cardNo, entity, facts, shown, hidden, tiles } \| null, pendingConditions: { conditions: [c0, c1], broader, deadlineAt, repick } \| null, reveal? }`: every table card carries only revealed tile values for non-owners; `myCard` and `pendingConditions` are private to the viewer (08 §24.5). For `SIEGE`, `currentRound` is `{ roundNo, phase: "PLAYING" \| "CLOSED", board, closedBy: (participantId \| null \| "OPEN")[], positions: { [participantId]: { row, col } }, paths: { [participantId]: { row, col }[] }, usedNames: EntityRef[], turnOf, turnNo, turnDeadlineAt, reachable: { row, col }[] }` (08 §25.9) |

**Segments (built P8d, 08 §19.7):** `segment:start { segmentNo, gameType, roundCount, firstRoundNo, config }` (`config`: that segment's public rules) before a segment's first round, `segment:end { segmentNo, results: [{ participantId, points, place, placePoints }] }` after its last; `round:start` adds `segmentNo`; `battle:found` carries `segments` (its `gameType` is the first segment's); the snapshot carries `segments` with results, `segmentNo`, the current `gameType` and `config`.

### 4.4 Session

| Type | Data | When |
|---|---|---|
| `auth:expiring` / `auth:revoked` | `{ expiresAt }` / `{}` | Session lifecycle |
| `error` | `{ code, message }` | Protocol violations not tied to an ack. `NO_CONTENT`: the bank has no published content of that game type in the player's locale, so no battle could start; `SERVER_ERROR`: the battle could not be created |

Clue text and entity names are localized per player, with the locale fixed at battle creation. All players get the same content in the same order, and in `BUZZER` every locale has the same number of reveal steps, so everyone sees the same share of the question at the same time (`08` §3.1).

## 5. Timing

- The server is the only clock. `startedAt`, `nextClueAt`, `answerDeadlineAt` and `turnDeadlineAt` are server timestamps.
- Clients compute `offset = serverTime − (t0 + rtt/2)` from `time:sync` (repeat 3-5 times, keep the lowest RTT) and render countdowns as `deadline − (Date.now() + offset)`.
- The client shows a clue when its `round:clue` arrives, not on its own timer. `nextClueAt` is for animations only.
- `latencyGrace` (config, small) tolerates network delay on answers and claims; later ones get `ANSWER_WINDOW_CLOSED` / `TURN_CLOSED`.
- **Buzz order is the order in which the server receives buzzes** (`08` §7). Clients may send their local time in metrics fields; the server never uses it to decide.

## 6. Disconnects and reconnection

1. Disconnect → the server records `disconnected_at` and emits `player:disconnected { participantId, graceUntil }` to the others. The battle **continues**: a disconnected player simply does not buzz; a held buzz runs out as a wrong answer; a grid turn runs out as a timeout.
2. Reconnect within grace → the client connects and emits `battle:resync { lastSeq }`. The server replies with `battle:snapshot` and resumes normal events; the others get `player:reconnected`.
3. Grace expired → that participant forfeits (`player:forfeited`). With one active participant left, the battle ends with `endReason: "FORFEIT"`. In a room battle with 3 or more players, the rest keep playing.
4. No active human left → `ABANDONED` (scoring policy for abandoned battles: DEC-33, default no points). A bot never keeps a battle alive alone.
5. Server restart (single-instance MVP) → in-progress battles become `ABANDONED`; reconnecting clients receive a snapshot with that status. Rooms survive (Postgres) and return to `LOBBY`; clients send `room:resync`.

## 7. Limits

| Limit | Value (Recommended) |
|---|---|
| Max payload | 4 KB per message |
| Message rate | 10 messages/second per socket; burst 20 |
| Activities per user | 1 (queue **or** room **or** battle) |
| Participants per battle | 2 in matchmaking; up to `room.maxPlayers` in rooms (DEC-38) |

## 8. Example: matchmaking falls back to a bot

```
C→S matchmaking:join {clientMsgId:a1, gameType:"CAREER"}      ack {accepted:true}
S→C matchmaking:queued {ticketId, queuedAt, botFallbackAt}
    ... no human found before botFallbackAt ...
S→C battle:found {battleId:B, gameType:"CAREER", mode:"MATCHMAKING", players:[{you, HUMAN}, {kind:"BOT", bot:{displayName}}], youParticipantId:P1, config, readyDeadlineAt}  seq 1
C→S battle:ready {clientMsgId:a2, battleId:B}                 ack {accepted:true}
S→C battle:started {players}                                    seq 2
S→C round:start {roundNo:1, gameType:"CAREER", answerKind:"PLAYER", stepCount:6}   seq 3
S→C round:clue {roundNo:1, index:1, clue:"سبورتنج لشبونة (2002–2003)", nextClueAt}  seq 4
S→C round:clue {roundNo:1, index:2, clue:"مانشستر يونايتد (2003–2009)", nextClueAt} seq 5
S→C round:buzzed {roundNo:1, participantId:P2, answerDeadlineAt}  seq 6   (the bot buzzes; reveal paused)
S→C round:wrong {roundNo:1, participantId:P2, answer:{entityId, name:"ناني"}, timedOut:false}  seq 7
S→C round:resumed {roundNo:1, nextClueAt}                       seq 8
S→C round:clue {roundNo:1, index:3, clue:"ريال مدريد (2009–2018)", nextClueAt}    seq 9
C→S round:buzz {clientMsgId:a3, battleId:B, roundNo:1}         ack {accepted:true}
S→C round:buzzed {roundNo:1, participantId:P1, answerDeadlineAt}  seq 10
    (the player types "رونالدوو" and sends it: one edit from the alias "رونالدو", so it is correct)
C→S round:answer {clientMsgId:a4, battleId:B, roundNo:1, answer:{text:"رونالدوو"}}  ack {accepted:true}
S→C round:result {roundNo:1, winnerParticipantIds:[P1], reveal:{steps:[…6 clubs], answer:{entityId, name:"كريستيانو رونالدو"}}, points, scores}  seq 11
...  (rounds per config)
S→C battle:completed {endReason:"COMPLETED", you:{placement:1, outcome:"WIN"}, placements, pointsPending:false}  seq N
```

## 8b. Example: grid turn

```
S→C round:start {roundNo:1, gameType:"GRID", rows:[Real Madrid, Barcelona, Juventus], cols:[Brazil, France, Argentina], firstTurnParticipantId:P1}
S→C grid:turn {roundNo:1, participantId:P1, turnDeadlineAt, attemptsLeft:1}
C→S grid:claim {clientMsgId:c1, battleId:B, roundNo:1, cell:{row:0,col:1}, answer:{text:"زيدان"}}   ack {accepted:true}
S→C grid:claimed {roundNo:1, cell:{row:0,col:1}, participantId:P1, player:{entityId, name:"Zinedine Zidane"}}
S→C grid:turn {roundNo:1, participantId:P2, turnDeadlineAt, attemptsLeft:1}
    ... until a line or a full board ...
S→C round:result {roundNo:1, winnerParticipantIds:[P1], reveal:{line:[[0,1],[1,1],[2,1]], sampleAnswers}, points, scores}
```

## 8c. Example: high press round

```
S→C round:start {roundNo:1, gameType:"HIGH_PRESS", base:{cardId:"club:Q8682", group:"CLUB", label:"لعب في ريال مدريد"}, pots:[6,10,16,24,34], pot:6, maxDepth:5, claimMinDepth:3, claimsLeft:{P1:1,P2:1}, burned:[], firstTurnParticipantId:P1}
S→C press:turn {roundNo:1, participantId:P1, depth:1, pot:6, canStack:true, canChallenge:false, canClaim:false, turnDeadlineAt, cards:[3 cards]}   // P2's copy has no cards
C→S press:stack {clientMsgId:h1, battleId:B, roundNo:1, cardId:"league:premier-league"}   ack {accepted:true}
S→C press:stacked {roundNo:1, participantId:P1, card:{cardId:"league:premier-league", group:"LEAGUE", label:"لعب في الدوري الإنجليزي الممتاز"}, depth:2, pot:10}
S→C press:turn {roundNo:1, participantId:P2, depth:2, pot:10, canStack:true, canChallenge:true, canClaim:false, turnDeadlineAt, cards:[…]}
C→S press:challenge {clientMsgId:h2, battleId:B, roundNo:1}   ack {accepted:true}            // P2: «أثبت!»
S→C press:prove-started {roundNo:1, kind:"CHALLENGE", callerId:P2, proverId:P1, pot:10, proveDeadlineAt}
C→S press:prove {clientMsgId:h3, battleId:B, roundNo:1, answer:{text:"بيل"}}   ack {accepted:true, data:{result:"RIGHT"}}
S→C round:result {roundNo:1, winnerParticipantIds:[P1], points:[{P1,10}], reveal:{outcome:"PROVEN", stack, pot:10,
      proof:{kind:"CHALLENGE", callerId:P2, proverId:P1, result:"RIGHT", entity:{name:"Gareth Bale"}},
      checks:[{cardId:"club:Q8682", fits:true, evidence:"ريال مدريد 2013–2022"}, {cardId:"league:premier-league", fits:true, evidence:"توتنهام هوتسبير 2007–2013"}],
      examples:[…]}, scores}
```

## 8d. Example: radar round

```
S→C round:start {roundNo:1, gameType:"RADAR", cards:[{entity:{name:"ميسي"}, facts:[{axis:"NATION", value:{label:"الأرجنتين"}}, …]}, 2 more], axes:["NATION","POSITION","BORN","UCL","WORLD_CUP","BALLON_DOR"], maxGuesses:8, scoutsLeft:1, hideDeadlineAt}   // each player's copy has their own 3 cards
C→S radar:hide {clientMsgId:r1, battleId:B, roundNo:1, card:2}   ack {accepted:true}
S→C radar:hidden {roundNo:1, participantId:P1, auto:false}
S→C radar:hidden {roundNo:1, participantId:P2, auto:false}
S→C radar:hunt {roundNo:1, huntDeadlineAt, maxGuesses:8, hidden:{entity:{name:"كافو"}, facts:[…]}}   // P1's copy: the card P1 hid for P2
C→S radar:guess {clientMsgId:r2, battleId:B, roundNo:1, answer:{text:"دروجبا"}}   ack {accepted:true, data:{result:"READ", guessesLeft:7}}
S→C radar:read {roundNo:1, participantId:P1, guessNo:1, entity:{name:"دروجبا"}, tiles:[
      {axis:"NATION", state:"NEAR", value:{label:"كوت ديفوار"}}, {axis:"POSITION", state:"HIT", value:{label:"مهاجم"}},
      {axis:"BORN", state:"NEAR", arrow:"UP", value:{number:1978}}, {axis:"UCL", state:"MISS", arrow:"DOWN", value:{number:1}},
      {axis:"WORLD_CUP", state:"HIT", value:{label:"شارك"}}, {axis:"BALLON_DOR", state:"HIT", value:{number:0}}]}
S→C radar:read {roundNo:1, participantId:P1, guessNo:1, tiles:[{axis:"NATION", state:"NEAR"}, {state:"HIT"}, {state:"NEAR"}, {state:"MISS"}, {state:"HIT"}, {state:"HIT"}]}   // P2's copy: colours only
C→S radar:guess {clientMsgId:r3, battleId:B, roundNo:1, answer:{text:"ماني"}}   ack {accepted:true, data:{result:"FOUND", guessesLeft:6}}
S→C round:result {roundNo:1, winnerParticipantIds:[P1], points:[{P1,1}], reveal:{outcome:"FOUND", finderId:P1, hidden:[{hiderId:P2, entity:{name:"ساديو ماني"}}, {hiderId:P1, entity:{name:"كافو"}}], readings:[…], bestHits:{P1:6, P2:3}}, scores}
```

## 8e. Example: siege round

```
S→all round:start {roundNo:1, gameType:"SIEGE", board:{size:5, cells:[{club:{id:"…", name:"مانشستر يونايتد"}, kind:"BALLON_DOR", title:"لاعب لعب في مانشستر يونايتد وكسب الكرة الذهبية"}, …×25]}, positions:{P1:{row:4,col:4}, P2:{row:0,col:0}}, firstMoverId:P1}
S→all siege:turn {roundNo:1, turnNo:1, participantId:P1, turnDeadlineAt, reachable:[{row:3,col:4}, {row:4,col:3}]}
C→S   siege:move {clientMsgId:s1, battleId:B, roundNo:1, cell:{row:3,col:4}, answer:{text:"كريستيانو رونالدو"}}   ack {accepted:true}
S→all siege:moved {roundNo:1, turnNo:1, participantId:P1, from:{row:4,col:4}, to:{row:3,col:4}, answer:{entityId:"…", name:"كريستيانو رونالدو"}}
      // (4,4) is now closed by P1; Cristiano Ronaldo joins the battle-wide used set
S→all siege:turn {roundNo:1, turnNo:2, participantId:P2, turnDeadlineAt, reachable:[{row:1,col:0}, {row:0,col:1}]}
C→S   siege:move {clientMsgId:s2, battleId:B, roundNo:1, cell:{row:0,col:1}, answer:{text:"كريستيانو"}}   ack {accepted:true}
S→all siege:missed {roundNo:1, turnNo:2, participantId:P2, cell:{row:0,col:1}, reason:"PLAYER_ALREADY_USED", usedName:"كريستيانو رونالدو"}
      // P2 stays at (0,0); (0,1) is burnt (closedBy: null)
S→all siege:turn {roundNo:1, turnNo:3, participantId:P1, turnDeadlineAt, reachable:[{row:2,col:4}, {row:3,col:3}]}
      // ... P1 times out on turn 3 -> server burns one seeded random reachable cell ...
S→all siege:missed {roundNo:1, turnNo:3, participantId:P1, cell:{row:2,col:4}, reason:"TIMEOUT"}
      // ... turns continue until P2 starts a turn with 0 reachable cells ...
S→all round:result {roundNo:1, questionId:"…", winnerParticipantIds:[P1], points:[{participantId:P1, points:10}, {participantId:P2, points:0}], scores:[{participantId:P1, score:10}, {participantId:P2, score:0}],
        reveal:{outcome:"TRAPPED", trappedId:P2, board:{closedBy:[…25 entries of participantId | null | "OPEN"]}, paths:{P1:[{row:4,col:4},{row:3,col:4},…], P2:[{row:0,col:0},…]}, answers:{"1":["كريستيانو رونالدو","بوبي تشارلتون"]}}}
```

## 8f. Example: forged round

```
S→C round:start {roundNo:1, gameType:"FORGED", toolsLeft:{cleanBluff:1, lens:1}, pointValues:{foundAndNamed:3, foundOnly:1, fooled:2, cleanCalled:3}}
S→C forged:forge {roundNo:1, card:{title:"نهائي دوري أبطال أوروبا 2019", home:{name:"توتنهام"}, away:{name:"ليفربول"}, score:{home:0, away:2}, goals:[{minute:2, team:"AWAY", scorer:{name:"محمد صلاح"}, assist:null, penalty:true}, …], lineups:{…}}, forgeableSlotIds:["G0S","G1S","G1A","H0",…,"HC","AC"], forgeDeadlineAt}   // P1's copy: the true card going to P2
C→S forged:forge {clientMsgId:f1, battleId:B, roundNo:1, slotId:"G1A", lie:{text:"هندرسون"}}   ack {accepted:false, code:"LIE_IS_THE_TRUTH"}
C→S forged:forge {clientMsgId:f2, battleId:B, roundNo:1, slotId:"G1A", lie:{text:"فابينيو"}}   ack {accepted:true, data:{slotId:"G1A", part:"GOALS", lie:{name:"فابينيو"}}}
S→C forged:progress {roundNo:1, phase:"FORGE", doneParticipantIds:[P1]}
S→C forged:progress {roundNo:1, phase:"FORGE", doneParticipantIds:[P1, P2]}
S→C forged:investigate {roundNo:1, card:{…the card P2 forged for P1…}, investigateDeadlineAt}
C→S forged:lens {clientMsgId:f3, battleId:B, roundNo:1}   ack {accepted:true, data:{part:"LINEUP"}}
C→S forged:accuse {clientMsgId:f4, battleId:B, roundNo:1, slotId:"H2", truth:{text:"سيسوكو"}}   ack {accepted:true}
S→C forged:progress {roundNo:1, phase:"INVESTIGATE", doneParticipantIds:[P1, P2]}
S→C round:result {roundNo:1, winnerParticipantIds:[P1], points:[{P1,3}, {P2,0}], reveal:{cards:[{investigatorId:P1, forgerId:P2, forged:{slotId:"H2", part:"LINEUP", lie:{name:"لوكاس مورا"}}, verdict:{kind:"ACCUSE", slotId:"H2", truth:{name:"موسى سيسوكو"}}, outcome:"FOUND_AND_NAMED", …}, {investigatorId:P2, forgerId:P1, forged:{slotId:"G1A", …}, verdict:{kind:"CLEAN"}, outcome:"FOOLED", …}]}, scores}
```

## 9. Example: private room

```
Host  REST POST /v1/battle-rooms                    → 201 {id:R, code:"K7M2QX", ...}
Host  (socket already connected; server joins it to room:R)
Friend REST POST /v1/battle-rooms/join {code:"K7M2QX"} → 200 {id:R, ...}
S→all room:updated {room:{members:[host, friend], version:2}}
Host  REST POST /v1/battle-rooms/R/start            → 202 {battleId:B}
S→all battle:found {battleId:B, mode:"ROOM", roomId:R, players:[...], ...}   seq 1
...   (same battle flow as above)
S→all battle:completed {...}                         seq N
S→all room:updated {room:{status:"LOBBY", currentBattleId:null, version:4}}   (rematch possible, DEC-42)
```

## 9b. Example: exclusive round (room of 3)

```
S→C round:start {roundNo:2, gameType:"EXCLUSIVE", captainId:P2, order:[P1,P2,P3], lists:[{title:"الفايزين بالكرة الذهبية 2000–2025", answerCount:14}, {title:"…", answerCount:9}, {title:"…", answerCount:23}], pickDeadlineAt}
C→S exclusive:pick {clientMsgId:x1, battleId:B, roundNo:2, list:0}   ack {accepted:true}            // P2, the captain
S→C exclusive:picked {roundNo:2, list:0, title:"الفايزين بالكرة الذهبية 2000–2025", answerCount:14, auto:false, slots:3, readSlot:2, readsPerRound:1, writeDeadlineAt}
C→S exclusive:write {clientMsgId:x2, battleId:B, roundNo:2, slot:0, answer:{text:"ميسي"}}   ack {accepted:true, data:{entries:[{slot:0, kind:"NAME", text:"ميسي"}]}}
S→C exclusive:progress {roundNo:2, participantId:P1, filled:1, locked:false}
C→S exclusive:write {clientMsgId:x3, battleId:B, roundNo:2, slot:1, answer:{text:"نيدفيد"}}   ack {…}
C→S exclusive:read {clientMsgId:x4, battleId:B, roundNo:2, targetId:P3, answer:{text:"رونالدينيو"}}   ack {accepted:true, data:{entries:[…, {slot:2, kind:"READ", text:"رونالدينيو", targetId:P3}]}}
C→S exclusive:lock {clientMsgId:x5, battleId:B, roundNo:2}   ack {accepted:true}
S→C exclusive:progress {roundNo:2, participantId:P1, filled:3, locked:true}
…   // P2 and P3 lock, or writeDeadlineAt
S→C round:result {roundNo:2, winnerParticipantIds:[P1], points:[{P1,5}, {P2,-1}, {P3,0}], reveal:{list:0, title:"…", rows:[
      {kind:"CLASH", entity:{name:"ميسي"}, participantIds:[P1,P2], points:{P1:0, P2:0}},
      {kind:"EXCLUSIVE", entity:{name:"نيدفيد"}, participantIds:[P1], points:{P1:2}},
      {kind:"BURNED", entity:{name:"رونالدينيو"}, participantIds:[P3], points:{P3:0}},
      {kind:"WRONG", entity:{name:"إنييستا"}, participantIds:[P2], points:{P2:-1}},
      {kind:"READ_HIT", entity:{name:"رونالدينيو"}, participantIds:[P1], targetId:P3, points:{P1:3}}],
    unsaid:[{name:"أوين"}, …], nextRoundAt}, scores}
```

## 9c. Example: who holds (room of 3)

```
S→all round:start {roundNo:1, gameType:"WHO_HOLDS", phase:"PICKING", hostParticipantId:P1, pickDeadlineAt, flipMs:5000, starAt:15, wrongLockMs:4000, seats:[{P1,"PICKING"},{P2,"PICKING"},{P3,"PICKING"}]}
S→P1  whoHolds:conditions {roundNo:1, conditions:[{id:"club:Q1422",kind:"club",label:"لعب في يوفنتوس"},{id:"honour:ballon-dor",kind:"honour",label:"كسب الكرة الذهبية"}], broader:0, deadlineAt, repick:false}
      // P2 and P3 receive their own distinct pairs privately
C→S   whoHolds:pick {clientMsgId:w1, battleId:B, roundNo:1, answer:{text:"بوفون"}}   ack {accepted:false, code:"PLAYER_MISSES_CONDITION", data:{conditions:[1]}}
C→S   whoHolds:pick {clientMsgId:w2, battleId:B, roundNo:1, answer:{text:"زيدان"}}   ack {accepted:true, data:{card:{cardNo:null, entity:{name:"زيدان"}, facts:[…6], conditions:[c0,c1]}, chooseDeadlineAt}}
S→all whoHolds:seat {roundNo:1, participantId:P1, state:"CHOOSING"}
C→S   whoHolds:show {clientMsgId:w3, battleId:B, roundNo:1, condition:0}   ack {accepted:true}
S→all whoHolds:seat {roundNo:1, participantId:P1, state:"READY"}
S→all whoHolds:card {roundNo:1, participantId:P1, cardNo:1, shown:c0, tiles:[{axis:"NATION",open:false},…×7], auto:false}   // P1's copy adds entity, all 7 values and hidden:c1
…     // P2 (cardNo:2) and P3 (cardNo:3) pick and show
S→all whoHolds:started {roundNo:1, nextFlipAt}
      // 5 s later: flip 1 on P2's card
S→all whoHolds:flip {roundNo:1, participantId:P2, cardNo:2, tile:1, axis:"POSITION", value:{label:"مهاجم"}, nextFlipAt}
      // 5 s later: flip 2 on P2's card
S→all whoHolds:flip {roundNo:1, participantId:P2, cardNo:2, tile:2, axis:"BORN", value:{number:1978}, nextFlipAt}
      // P1 guesses wrong -> locked 4 s across all cards (text never broadcast)
C→S   whoHolds:guess {clientMsgId:w4, battleId:B, roundNo:1, targetId:P2, cardNo:2, answer:{text:"أنيلكا"}}   ack {accepted:true, data:{result:"WRONG", lockedUntil}}
S→all whoHolds:missed {roundNo:1, guesserId:P1, participantId:P2, cardNo:2}
      // P3 guesses P2's card right (+3) -> P2 re-picks while the room keeps playing
C→S   whoHolds:guess {clientMsgId:w5, battleId:B, roundNo:1, targetId:P2, cardNo:2, answer:{text:"دروجبا"}}   ack {accepted:true, data:{result:"RIGHT"}}
S→all whoHolds:named {roundNo:1, guesserId:P3, participantId:P2, cardNo:2, entity:{name:"ديدييه دروجبا"}, openTiles:2, points:{P3:3}, counts:{P1:0,P2:0,P3:3}}
S→all whoHolds:seat {roundNo:1, participantId:P2, state:"PICKING"}
S→P2  whoHolds:conditions {roundNo:1, conditions:[cA,cB], broader:0, deadlineAt, repick:true}
      // P2 re-picks cardNo:4 while P1 and P3 keep playing
C→S   whoHolds:pick {clientMsgId:w6, battleId:B, roundNo:1, answer:{text:"بيل"}}   ack {accepted:true, data:{card:{…}, chooseDeadlineAt}}
C→S   whoHolds:show {clientMsgId:w7, battleId:B, roundNo:1, condition:0}   ack {accepted:true}
S→all whoHolds:card {roundNo:1, participantId:P2, cardNo:4, shown:cA, tiles:[…×7], auto:false}
…     // later: P3 reaches 15 points -> earns a star, every count resets to 0
S→all whoHolds:star {roundNo:1, participantId:P3, stars:{P1:0,P2:0,P3:1}, counts:{P1:0,P2:0,P3:0}}
      // room host P1 ends the room
C→S   whoHolds:end {clientMsgId:w8, battleId:B, roundNo:1}   ack {accepted:true}
S→all round:result {roundNo:1, endReason:"HOST_ENDED", reveal:{
        cards:[{participantId:P1, cardNo:1, entity:{name:"زيدان"}, shown:c0, hidden:c1}, …],
        players:[{participantId:P3, stars:1, count:0, named:5, survived:0}, {participantId:P1, stars:0, count:0, named:2, survived:1}, {participantId:P2, stars:0, count:0, named:1, survived:0}],
        fastestCatch:{guesserId:P3, participantId:P2, entity:{name:"ديدييه دروجبا"}, openTiles:2}},
      scores:[{participantId:P1, score:0}, {participantId:P2, score:0}, {participantId:P3, score:1}]}
S→all battle:completed {endReason:"COMPLETED", placements:[{participantId:P3, placement:1, score:1}, {participantId:P1, placement:2, score:0}, {participantId:P2, placement:2, score:0}], pointsPending:false}
```

