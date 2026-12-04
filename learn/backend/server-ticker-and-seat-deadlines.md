# Server-side ticker and per-seat deadlines
> An open-ended live game stays deterministic when a single pure rules machine drives one recurring clock and scoped per-seat timers through `SCHEDULE` / `CANCEL` effects.

**Problem:** in `WHO_HOLDS`, cards flip every 5 s while seats independently choose a shown condition (8 s), re-pick after being caught (20 s), or wait out a 3 s survival grace — all in parallel without rounds ending between them. Scattered `setInterval` calls drift, race with guesses, and leak after a room closes.

**How:**
- **One flip ticker, rescheduled on fire:** `who-holds-rules.ts` emits `SCHEDULE flip` at `now + flipMs`. On each tick, it flips one random face-down tile across active cards and emits the next `SCHEDULE flip`.
- **Scoped per-seat keys:** choose (`choose:<seat>`), re-pick (`repick:<seat>`), and survival grace (`survive:<seat>:<cardNo>`) each carry the seat and card number so a replaced card cancels or ignores stale timers.
- **No timers for lockouts:** a wrong guess only stores `lockedUntil` and checks it on the next guess command.
- **One queue per battle:** `LiveBattle` serializes timer callbacks and player commands, so a guess arriving on the exact millisecond of a survival tick cannot both catch and survive the same card.

**In our code:** `handleTimer` and timer key helpers in [who-holds-rules.ts](../../apps/backend/src/modules/battles/domain/games/who-holds-rules.ts); effect scheduling in [who-holds-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/who-holds-round-runner.ts).

**Watch out:** always pass the card number in `survive:<seat>:<cardNo>` (or verify `seat.card?.cardNo`) so a late timer from an older card never awards survival to its replacement.

**Check yourself:** why reschedule the flip ticker on every fire instead of using a single `setInterval` in the runner?
<details><summary>Answer</summary>Rescheduling via `SCHEDULE` effects keeps all timing decisions inside the pure rules (unit-testable with a fake clock, automatically cancelled on `END_ROUND`) and guarantees the next tick cannot overlap a slow handler.</details>
