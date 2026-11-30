# One event, one copy per viewer
> When two players may see different parts of the same fact, the server builds each copy for its viewer and never sends the full one.

**Problem:** in RADAR both players see that I guessed a player, but only I may see which one and the exact values. If the server sent one event with everything and the app hid the secret parts, a modified app could read them.

**How:**
- The runner emits through `host.emit(type, viewer => data)`: the engine calls the function once per viewer, so each socket gets its own payload.
- `guessView` returns the full reading to the guesser (entity, arrows, values) and only `{ axis, state }` per tile to the other player. A config value (`rivalReading`) can cut it down to a count.
- The snapshot for a reconnecting player uses the same function, so a resync can never show more than the live events did.

**In our code:** `guessView` and `snapshotFor` in [radar-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/radar-round-runner.ts). Test: `plays RADAR` in [battles.e2e-spec.ts](../../apps/backend/test/e2e/battles.e2e-spec.ts) checks that the bot's readings carry no entity, value or arrow.

**Watch out:** the reveal at the end of the round is the one place everything is sent to both, and it is built from the same state: check it is only built after the round ended.

**Check yourself:** why is the check in the e2e test written on what the client received, not on what the server built?
<details><summary>Answer</summary>A bug could build the right object and still serialize the wrong one. Only what arrives on the socket is what a cheating client could read.</details>
