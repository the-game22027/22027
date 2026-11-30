# Private until the reveal: the app only holds what the server sent
> In a hidden-information game the client keeps your own entries and other players' counts, never their text.

**Problem:** in `EXCLUSIVE` everyone types names in secret, and a name scores only if nobody else wrote it. If the app stored or even received what the others typed, a modified client could read it and win.

**How:**
- The server never sends it. `exclusive:progress` has `filled` and `locked` only, so the model has no field that could hold another player's text ([exclusive_parts.dart](../../apps/mobile/lib/features/battles/games/exclusive/domain/models/exclusive_parts.dart)).
- Your own slots come back in the ack of each write, clear and read. The app replaces its copy with the echo instead of editing it, so the server's version always wins.
- Removing a name frees the slot and an `exclusive:clear` ack returns the new list; the app never guesses what is left.
- The reveal is one `round:result` with every row in play order. The app plays it row by row; it never judges or scores.
- A reveal missed in the background is in the snapshot of the next resync, so the same reader draws it.

**In our code:** [exclusive_actions.dart](../../apps/mobile/lib/features/battles/games/exclusive/presentation/actions/exclusive_actions.dart), [exclusive_snapshot_reader.dart](../../apps/mobile/lib/features/battles/games/exclusive/data/parsers/exclusive_snapshot_reader.dart).

**Check yourself:** why does a lock show as yours as soon as the ack arrives, when the server will also send `exclusive:progress`?
<details><summary>Answer</summary>The ack and the event are two messages and may arrive in either order. Showing it on the ack avoids a button that stays active after the server refused further writes; the event then confirms the same state.</details>
