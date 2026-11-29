# Looping worlds and reduced motion
> A background that moves is a function of one number `0..1` that wraps, drawn by a `CustomPainter` that repaints on every tick.

**Problem:** a still background reads as a flat colour, but a loop that jumps at its end, or that ignores "reduce motion", looks broken or hurts people.
**How:**
- One `AnimationController.repeat()`; the painter gets it as `super(repaint: loop)`, so only the canvas repaints, not the widget tree.
- Make every moving thing use a whole number of laps per loop (`t * 2`, `sin(2π·t)`), so the last frame meets the first.
- `MediaQuery.disableAnimationsOf` on: stop the controller at one calm frame.
- `RepaintBoundary` around it so the cards above never repaint with it.
**In our code:** [world_loop.dart](../../apps/mobile/lib/core/design/worlds/world_loop.dart), [arena_world.dart](../../apps/mobile/lib/core/design/worlds/arena_world.dart), [world_motes.dart](../../apps/mobile/lib/core/design/worlds/world_motes.dart).
**Watch out:** `pumpAndSettle` never returns while a loop runs; tests turn motion off with `accessibilityFeaturesTestValue` (`isMotionOff` in `arena_harness.dart`).
**Check yourself:** why does `t * 1.5` make a visible jump when the loop restarts?
<details><summary>Answer</summary>At t=1 the value is 1.5, which is not a whole lap, so the position differs from t=0.</details>
