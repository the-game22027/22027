# One loop, many animated scenes
> A scene that is a pure function of time `t` (0 → 1) loops without a seam and costs one controller.

**Problem:** 15 game cards on one screen, each with its own moving drawing. One `AnimationController` per drawing part would be hard to keep in step and hard to stop.
**How:**
- One `WorldLoop` per scene repeats a value 0 → 1; the painter gets it as `repaint:`, so only the canvas repaints, never the widget tree.
- Each part reads `t`: shifted (`shiftLoopTime`) for a delay, repeated (`repeatLoopTime`) to run twice per loop, eased between two moments (`easeBetween`).
- Draw on a fixed stage (390 × 200), then scale with `max(w/390, h/200)` and centre: that is SVG's `slice`, so a narrow card crops the sides, never the middle.
- Reduced motion (`MediaQuery.disableAnimations`): the loop stops on one calm frame.

**In our code:** [game_art.dart](../../apps/mobile/lib/core/design/games/art/game_art.dart), [art_pen.dart](../../apps/mobile/lib/core/design/games/art/art_pen.dart), [world_loop.dart](../../apps/mobile/lib/core/design/worlds/world_loop.dart).
**Watch out:** a test that waits with `pumpAndSettle` never settles while a loop runs: pump the screen with motion off.
**Check yourself:** why does the painter take the animation in `super(repaint: loop)` instead of the widget calling `setState` on every tick?

<details><summary>Answer</summary>`repaint:` makes only the paint step run again each frame; `setState` would rebuild and re-lay-out the widgets too, for a picture that changed only its pixels.</details>
