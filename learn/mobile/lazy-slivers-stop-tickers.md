# Lazy slivers stop off-screen animations
> A widget that is never built cannot tick. Build a long list lazily and the cards you scrolled past stop costing frames.

**Problem:** the play home showed 15 animated game cards in one `SingleChildScrollView` + `Column`. A `Column` builds every child, so all 15 `AnimationController`s ran every frame, even the 11 you could not see.
**How:**
- `CustomScrollView` takes **slivers**: pieces of a scrollable that build only what is near the viewport.
- `SliverList.builder` calls `itemBuilder` for a row only when it enters the viewport plus a small `cacheExtent` (250 px by default), and disposes it when it leaves. Its `State.dispose` disposes the controller, so the ticker stops.
- `SliverToBoxAdapter` puts one normal box (our top part) into the sliver list; `SliverMainAxisGroup` groups slivers so a `SliverPadding` can wrap them all.
- The trade-off: a card's animation restarts from 0 when it comes back. For a looping scene nobody notices.
- The alternative, `TickerMode(enabled: false)`, keeps the widget alive but mutes it. It needs a visibility check per card, which costs more code.

**In our code:** [play_home_screen.dart](../../apps/mobile/lib/features/battles/arena/presentation/views/play_home_screen.dart), [play_games_grid.dart](../../apps/mobile/lib/features/battles/arena/presentation/widgets/play_games_grid.dart), test [play_home_ticking_test.dart](../../apps/mobile/test/features/battles/arena/play_home_ticking_test.dart).
**Watch out:** in tests, `find.byType(GameCard).at(5)` fails when row 3 is not built yet. Find a card by what it is, then `scrollUntilVisible` and `ensureVisible`, because a card in the cache area is built but still off screen.
