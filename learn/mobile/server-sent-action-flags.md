# Server-sent action flags and per-viewer fields
> The server tells each player what they may do now (`canStack`, `canChallenge`, `canClaim`) and what only they may see (their dealt cards). The app shows that; it never works it out.

**Problem:** in الضغط العالي a claim is allowed "from card 3, once per round, or earlier when no card can be dealt". If the app copied that rule to enable the button, the next config change (DEC-89 is still pending) would leave the button lying. Hidden cards are worse: an app that "knows" the opponent's cards can be read by a cheater.

**How:**
- `press:turn` carries the flags for the player on turn. The reducer stores them as they are; any later event of the round (`press:stacked`, `press:prove-started`) turns them off until the next `press:turn`.
- The same event goes to both players, but only the player on turn's copy has `cards`. A missing field means "not yours": the app keeps an empty list and never guesses.
- A reconnect snapshot carries the same flags and, for the player on turn only, the same cards, so a restored screen looks exactly like the live one.
- A button the server would refuse anyway still gets a refusal code (`CLAIM_TOO_EARLY`); the flag only avoids showing it.

**In our code:** [high_press_events.dart](../../apps/mobile/lib/features/battles/games/high_press/domain/events/high_press_events.dart) (`HighPressTurnStarted`), [high_press_reducer.dart](../../apps/mobile/lib/features/battles/games/high_press/domain/reducers/high_press_reducer.dart) (`_withoutTurnActions`), [high_press_snapshot_reader.dart](../../apps/mobile/lib/features/battles/games/high_press/data/parsers/high_press_snapshot_reader.dart), [high-press-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/high-press-round-runner.ts) (`snapshotFor`, `emitEvent`), `WEBSOCKET.md` §8c.

**Watch out:**
- Never derive a flag from other state ("depth ≥ 3 so claim is on"). If the flag is missing, the button is off.
- An event replayed after a snapshot must not apply twice: `press:stacked` with a depth the stack already has is ignored.

**Check yourself:** the opponent's `press:turn` arrives without `cards`. Why not show three face-down cards from the config's `cardsPerTurn`?
<details><summary>Answer</summary>The server may deal fewer (no card narrows the stack, or max depth). Three face-down cards would then tell you something false about the opponent's hand. Show only what the server sent: "the opponent is choosing".</details>
