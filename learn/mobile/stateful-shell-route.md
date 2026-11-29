# Tabs that remember: StatefulShellRoute
> go_router keeps one navigation stack per tab under a shared bottom bar, so switching tabs never loses your place.

**Problem:** with plain routes, opening a match's details, switching to الترتيب and back drops you at the matches list again. Each tab needs its own history.

**How:**
- `StatefulShellRoute.indexedStack` builds the shell (our `AppShell` with `MatchNavBar`) and an `IndexedStack` of branches; each `StatefulShellBranch` is one tab with its own routes.
- `navigationShell.goBranch(index)` switches tab; `initialLocation: true` on a second tap of the current tab returns it to its root.
- A route outside the shell (`/play`, sign-in) is pushed over it, full screen, without the bar.
- Each feature exports its routes list (`matchesTabRoutes`, `squadTabRoutes`), so the router only puts lists together.

**In our code:** [router.dart](../../apps/mobile/lib/app/router.dart), [app_shell.dart](../../apps/mobile/lib/app/shell/app_shell.dart), tests in [app_shell_test.dart](../../apps/mobile/test/app/app_shell_test.dart).

**Watch out:** every branch stays alive in the `IndexedStack`, so a tab's providers keep running while hidden; dispose expensive work (sockets, timers) on leaving, not on rebuild.

**Check yourself:** why is the arena (`/play`) outside the shell instead of a fifth branch?
<details><summary>Answer</summary>The center button is an action, not a place: the arena takes the full screen without the bar, and leaving it must return to whichever tab you came from.</details>
