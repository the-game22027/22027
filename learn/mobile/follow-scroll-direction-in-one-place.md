# Let the shell listen to every tab's scroll
> A `NotificationListener` above the pages hears all their scrolls, so no page has to know the nav bar exists.

**Problem:** the floating nav bar should shrink to its icons when a page scrolls down and come back when it scrolls up. Wiring each tab's scroll controller to the bar means four edits now and one more for every new tab.

**How:**
- `ScrollUpdateNotification` bubbles up the tree. `AppShell` wraps its tabs in one `NotificationListener<ScrollNotification>` and feeds `pixels` and `scrollDelta` to `NavDockScrollTracker`.
- The tracker is plain Dart: near the top the bar is full; it shrinks after about 14 px of travel one way and returns after the same travel back, so a jitter changes nothing. A direction change restarts the count.
- Only vertical scrolls near the top of the page count (`metrics.axis`, `depth`), so a row of cards that scrolls sideways does not shrink the bar.
- The shell keeps the space the full bar covers, so the page never jumps when the bar shrinks. A card that sits on the bar (my rank) reads `navDockCompactProvider` and moves down with it.

**In our code:** [nav_dock_scroll_tracker.dart](../../apps/mobile/lib/core/navigation/nav_dock_scroll_tracker.dart), [app_shell.dart](../../apps/mobile/lib/app/shell/app_shell.dart), [leaderboard_screen.dart](../../apps/mobile/lib/features/leaderboards/presentation/views/leaderboard_screen.dart).

**Watch out:** return `false` from `onNotification` so the notification keeps bubbling; the leaderboard's own listener (next page) still needs it.

**Check yourself:** why does the tracker take `scrollDelta` instead of comparing `pixels` with the last `pixels` itself?
<details><summary>Answer</summary>Each tab keeps its own scroll position, so after a tab switch the first notification would compare two different pages and look like a huge jump. `scrollDelta` is the move of this one notification.</details>
