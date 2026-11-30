# Play a server-sent reveal row by row
> The server sends the whole reveal at once; the app only decides how fast to show it, never what it says.

**Problem:** in `EXCLUSIVE` one `round:result` holds every row of the reveal (clash, exclusive, read, wrong). Showing them all at once kills the moment, but the app must not judge or score anything to build suspense.

**How:**
- A `Timer.periodic` (the server's `revealStepMs`) raises a counter, and row `i` is dimmed until `i < counter` ([exclusive_reveal_view.dart](../../apps/mobile/lib/features/battles/games/exclusive/presentation/views/exclusive_reveal_view.dart)).
- Scores on the bar are the server's final scores minus the rows not shown yet, so they grow with the reveal and end exactly on the server's numbers ([exclusive_reveal_scores.dart](../../apps/mobile/lib/features/battles/games/exclusive/presentation/widgets/exclusive_reveal_scores.dart)).
- A reveal found in a snapshot (the app was in the background) skips the animation and shows every row.
- "Skip" changes only what this screen shows.

**Testing:** a widget test's fake clock never runs real event queues, so a helper that waits on them (our session harness) hangs the test. Run it inside `tester.runAsync`, then drive the timer with `tester.pump(duration)`.

**Check yourself:** why subtract the rows not shown yet instead of adding each row's points to the old score?
<details><summary>Answer</summary>The old score is not known after `round:result` replaced it. Starting from the server's final score and removing what is still hidden needs no copy of the past and always ends on the server's number.</details>
