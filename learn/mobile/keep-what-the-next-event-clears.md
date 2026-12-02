# Keep what the next event clears
> Two server events can land in the same frame. If the second one clears state the screen still needs, read the first one from the event stream, not from the rebuilt state.

**Problem:** `round:result` sets `currentRound` to null (`battle_reducer.dart`). The server sends `oneTwo:missed` and then `round:result` back to back, and `hex:claimed` and then `round:result` too. Flutter rebuilds once per frame, so `didUpdateWidget` may never see the round with the miss or the final claim. The result screen then loses "كريم قال: ليونيل ميسي" or the cell that settled the board.

**How:**
- The screen listens to `battleSocketConnectionProvider.events` (as THREAD does for "rival ahead") and stores what it needs: `OneTwoMissed.entity`, and `HexCellClaimed` folded into the last board.
- It also keeps the last `HexRound` it saw, because the result needs the board's letters, sides and clears.
- It only copies what the server sent. It never computes a winner or a score.

**In our code:** `games/one_two/presentation/views/one_two_screen.dart` (`_rememberMissedEntity`), `games/hex/presentation/views/hex_screen.dart` (`_onServerEvent`, `_lastBoard`), and the test `test/features/battles/games/one_two/one_two_screen_test.dart`, which sends both events without a frame between them.

**Watch out:** a test that pumps after every event hides this bug. Send the two events back to back, then pump.

**Check yourself:** why not make the reducer keep the closed round after `round:result`?
<details><summary>Answer</summary>Every game's screen reads "no current round" as "between rounds". Keeping it would change all of them. The screen that needs the extra fact keeps it itself.</details>
