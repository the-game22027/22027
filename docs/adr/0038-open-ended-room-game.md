# ADR-0038: Open-ended room game (`WHO_HOLDS`), room host in runners, and private events

- **Status:** Accepted
- **Date:** 2026-12-04
- **Related:** ADR-0015 (game types), ADR-0025 (segments), ADR-0027 (player facts), `docs/architecture/08-battle-games.md` §24, `docs/api/WEBSOCKET.md` §3/§4/§9c, DEC-97

## Context
Every game built so far runs a fixed number of rounds (`roundCount`), or stops when a player reaches `targetScore`. `WHO_HOLDS` (مين معاه؟, N14) is a social room game with no fixed end: players pick secret cards, tiles flip on a live server ticker, points reset to 0 whenever someone earns a star at `starAt`, and the session runs until the **room host** ends it (or a safety time cap `maxMatchMs` is hit, or active players drop below `players.min`).

Fitting `WHO_HOLDS` cleanly into the shared battle engine without game-specific branches raises four small architectural questions:
1. **Mixing with other games in a room:** a game with no natural end cannot sit in the middle of a multi-segment room lineup.
2. **Knowing the room host inside a round runner:** `whoHolds:end` is accepted only from the room host (`NOT_ROOM_HOST` for everyone else), and if the host leaves mid-match, host control must pass to another remaining member so the room is never trapped.
3. **Reusing another game's content lines:** `WHO_HOLDS` introduces no new bundle content; it draws its player pool from a `RADAR` pool line (filtered by the room's topic, P8c) and reads `RadarProfilesIndex` + `PressFactsIndex`.
4. **Owner-only events and structured rejection data:** `whoHolds:conditions` must be delivered **only** to the seat receiving new conditions (never broadcast), while clients enforce strict `seq === lastSeq + 1` gap detection; and two rejections (`PLAYER_MISSES_CONDITION`, `HAND_LOCKED`) carry structured `data` in the ack.

## Decision

1. **One open round that plays alone (`playsAlone`, `roomsOnly`):**
   - `WHO_HOLDS` runs as `roundCount: 1` inside the existing battle engine. The round stays open until `whoHolds:end` from the room host (`HOST_ENDED`), `maxMatchMs` elapses (`TIME_UP`), or active players fall below `players.min` (`TOO_FEW_PLAYERS`).
   - `CommonGameSettings` gains optional `roomsOnly?: boolean` and `playsAlone?: boolean`.
   - `isPlayableInMatchmaking` refuses any game with `roomsOnly: true`.
   - Room setup (`PATCH /v1/battle-rooms/{roomId}`) refuses any segment list with `segments.length > 1` that contains a `playsAlone: true` game, returning `GAME_PLAYS_ALONE`. Mobile room setup enforces the same rule in the UI (selecting a `playsAlone` game deselects the others, and vice versa).

2. **Smallest change for the runner to know the room host:**
   - `RoomService.startBattle` passes `hostUserId: room.hostUserId` into `BattleEngine.createRoomBattle`.
   - `LiveBattle` tracks `roomHostParticipantId: ParticipantId | null` (the participant whose `userId === hostUserId`, `null` in matchmaking). If that participant forfeits mid-battle, `LiveBattle` transfers `roomHostParticipantId` to the earliest-seated remaining active human participant (seats follow `room.members` join order, matching `findHostAfterLeaving` in `room-rules.ts`).
   - `RoundHost` exposes `roomHostParticipantId(): ParticipantId | null`. `WhoHoldsRoundRunner` reads it when checking `whoHolds:end` and includes `hostParticipantId` in `round:start` and `currentRound` snapshots so the mobile UI knows whether to show the end control.

3. **Content pool indirection (`contentGameType`):**
   - `CommonGameSettings` gains optional `contentGameType?: GameType`.
   - `BattleEngine.pickContent` and `RoomTopicsQuery.findTopicsForGame` query `game.contentGameType ?? gameType`.
   - `LiveBattle.startNextRound` selects the round runner by `this.segment.gameType` instead of `content.body.gameType`, so `WHO_HOLDS` receives a `RADAR` pool line while running `WhoHoldsRoundRunner`.

4. **Per-participant `seq` for owner-only events and structured rejection data:**
   - `LiveBattle` tracks `seq` per participant (`Map<ParticipantId, number>`). Broadcasts (`emit`) increment every human participant's `seq` by 1 (preserving exact parity with existing games). Private events (`RoundHost.emitTo(participantId, type, dataFor)`) send only to that participant and increment only their `seq`, guaranteeing zero data leaks and zero `seq` gaps on other clients. `snapshotFor(viewer)` returns that viewer's own `seq`.
   - `RoundCommandOutcome` and `Rejection` allow optional `data?: Record<string, unknown>` on rejected acks (`{ accepted: false, code, data }`) so `PLAYER_MISSES_CONDITION` (`{ conditions }`) and `HAND_LOCKED` (`{ lockedUntil }`) return machine-readable details without changing successful acks.

## Alternatives considered
- **Add a new "endless battle" engine mode outside rounds:** duplicates readiness, persistence, resync, forfeit, placement and completion logic for one game. Running one open round reuses the whole engine unchanged.
- **Query `RoomRepository` from `WhoHoldsRoundRunner` on every `whoHolds:end`:** adds I/O and a new port to `RoundHost` for one id the room service already had at battle creation.
- **Broadcast empty `whoHolds:conditions` payloads to non-owners to keep one shared `seq`:** sends unnecessary packets to every player and weakens the hidden-information boundary ("no event reaches a non-owner"). Per-participant `seq` is ~10 lines and eliminates both issues.

## Consequences
+ One open round fits the existing battle lifecycle, scoring (`placeParticipantsByScore` on stars), question stats (`RADAR` pool line), and room rematch flow without a second engine path.
+ Hidden information is enforced at the transport boundary: non-owners never receive `whoHolds:conditions`.
+ Any future room-only, solo-segment, or host-ended game reuses `roomsOnly`, `playsAlone`, `contentGameType`, `roomHostParticipantId()`, and `emitTo()` with no engine changes.
− `LiveBattle` stores one `seq` counter per participant instead of one number per battle (negligible: ≤ 8 entries).
