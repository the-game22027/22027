# Rebuild only when the shown value changes
> A 4 Hz clock should not rebuild a whole screen that only shows whole seconds.

**Problem:** `ServerClockTicker` wrapped a whole `BattleScaffold`: world, bar and body rebuilt four times a second for a timer that changes once a second.
**How:**
- Move the ticker down to the widget that shows time (the body or the answer bar).
- Or use `ServerClockSelector<T>`: it polls the server clock but calls `builder` only when `select(serverNow)` returns a different value (a record such as `(int, int)` compares by value).
- Keep reading the server clock, never the device's.
**In our code:** `server_clock_ticker.dart`, `mines_turns_view.dart`, `vault_active_play_view.dart`, test `server_clock_selector_test.dart`.
**Watch out:** a painter with `shouldRepaint` already skips repaint, but the rebuild above it still costs layout and widget work.
**Check yourself:** when is the plain ticker still right?
<details><summary>Answer</summary>When the content really changes every tick, like a progress bar share.</details>
