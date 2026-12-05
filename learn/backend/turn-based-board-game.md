# Turn-based shrinking board games
> A pure rules class owns the board, legal moves, and termination check; the runner only resolves text answers, timers, and snapshots around it.

**Problem:** in `SIEGE`, every turn closes one cell until a player starts a turn with zero reachable neighbours. If legality checks, text judging, and timer callbacks mutate shared state directly, an out-of-turn click or slow DB lookup can spend the wrong turn or close a cell twice.

**How:**
- Enforce a strict refusal order before spending the turn: `NOT_YOUR_TURN` → `CELL_NOT_REACHABLE` → `EMPTY_ANSWER` → `ANSWER_WINDOW_CLOSED`. Any refusal returns an ack error and leaves state unchanged.
- Capture `receivedAt` and `turnNo` before `await`ing the database (`AnswerChecker.judgeTypedText`), then verify `turnNo` did not move while awaiting.
- Keep `SiegeRules` pure: pass `now: Date` and a timeout-cell chooser `(reachable) => cell`, so seeded property tests can prove every board terminates in at most `size² − 2` turns with zero timers or I/O.
- Pass battle-wide `usedPlayers` (by catalog entity id, never raw text) across boards via `RoundResult.carryOver`.

**In our code:** pure state transitions and `findReachableCells` in [siege-rules.ts](../../apps/backend/src/modules/battles/domain/games/siege-rules.ts); judging, timers, bot turns, and `carryOver` in [siege-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/siege-round-runner.ts); 200-seed termination proof in [siege-rules.spec.ts](../../apps/backend/src/modules/battles/domain/games/siege-rules.spec.ts).

**Watch out:**
- Check "trapped" (`reachable.length === 0`) at the **start** of the next turn and **before** the `maxTurns` safety stop, so the last legal move closes the board as `TRAPPED` rather than `MAX_TURNS`.
- Always pass `usedPlayers` into `AnswerChecker.judgeTypedText`, so ambiguous names like «رونالدو» prefer an unused footballer over an already-used one.

**Check yourself:** why key the battle-wide used set by catalog `entityId` instead of normalized typed text?
<details><summary>Answer</summary>Two different footballers can share a surname or nickname (Ronaldo Nazário and Cristiano Ronaldo); keying by entityId lets both be played once while blocking the same footballer from being reused under a different spelling or alias.</details>
