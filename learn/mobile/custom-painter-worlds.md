# Drawing backgrounds in code (CustomPainter + a look per state)
> A game world is a few gradients and circles drawn by a `CustomPainter`; a state change blends two "looks" instead of swapping two images.

**Problem:** every game needs its own background that reacts to the game (buzz = amber, wrong = red). Images or Rive files would mean one asset per state, no smooth change between states, and files no agent can edit as text.

**How:**
- **A look is plain data.** `StudioLook` holds one tint and one strength per layer, copied from the preview's `looks` table. `blendTowards(target, progress)` mixes two looks, field by field (`Color.lerp`, `lerpDouble`).
- **One engine for every world.** `GameWorld<T>` takes a look and a painter. When the look changes, a `TweenAnimationBuilder` with a custom `Tween` calls `blendTowards` on every frame for 0.45 s, and then nothing moves (battery).
- **Shared layers.** `paintRadialGlow`, `paintBeam`, `paintRing`, `paintFadingDotGrid` and `paintLamps` are functions, so a new world only picks and places them.
- **Design space.** `DesignSpace` maps the 390 × 844 artboard to the real screen, so the painter keeps the designer's numbers.
- **`RepaintBoundary`** keeps the world in its own layer: the screen on top can rebuild without redrawing the background.

**In our code:** [game_world.dart](../../apps/mobile/lib/core/design/worlds/game_world.dart), [world_layers.dart](../../apps/mobile/lib/core/design/worlds/world_layers.dart), [pitch_world.dart](../../apps/mobile/lib/core/design/worlds/pitch_world.dart), [studio_world.dart](../../apps/mobile/lib/features/battles/games/reveal/presentation/widgets/studio_world.dart).

**Watch out:**
- `shouldRepaint` must compare looks. Return `true` always and the world redraws on every rebuild. That's why looks implement `==`.
- `MaskFilter.blur` is not free: keep it for a few shapes (beams, lamp halos), never the whole screen.
- Golden tests (`matchesGoldenFile`) are the way to test pictures: run `flutter test --update-goldens` after a deliberate change, then look at the PNGs before committing them.

**Check yourself:** why does a look need `==` if the painter draws the same thing anyway?
<details><summary>Answer</summary>`shouldRepaint` uses it. Without it, every rebuild of the screen above (a timer ticking each second) would redraw the whole background.</details>
