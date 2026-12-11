# Hold a value back while an animation carries it
> When a number flies onto a score, the score must not show the new value before the number lands. Keep the server's value as the truth, and subtract what is still in the air.

**Problem:** `round:result` changes the scores at once. If the top bar shows them, «+14» flies onto a score that already says 27, and the count-up is lost.

**How:**
- The overlay that runs the flights shares `pointsInFlight` through an `InheritedWidget` (`PointsFlightScope`).
- The bar shows `serverScore − pointsInFlight[id]`. When a flight lands, its entry goes, the bar rebuilds, and `BattleBarScore` counts up from the old number.
- The holdback is set in `didUpdateWidget`, the same build as the new state, so not one frame shows the new score early.
- Where to land: each score registers its `BuildContext` as an anchor, and the flight asks it for its centre with `localToGlobal`.
- Reduced motion: no flight, no holdback.

**In our code:** [points_flight_overlay.dart](../../apps/mobile/lib/features/battles/engine/presentation/widgets/feedback/points_flight_overlay.dart), [points_flight_scope.dart](../../apps/mobile/lib/features/battles/engine/presentation/widgets/feedback/points_flight_scope.dart), [points_flight_test.dart](../../apps/mobile/test/features/battles/engine/feedback/points_flight_test.dart).

**Watch out:** the app never computes a score. The number that flies and the score it lands on are the server's; the app only delays showing them.

**Check yourself:** why is the holdback set in `didUpdateWidget` and not in a post-frame callback?
<details><summary>Answer</summary>A post-frame callback runs after the frame is drawn, so that frame would already show the new score. `didUpdateWidget` runs before `build` in the same frame.</details>
