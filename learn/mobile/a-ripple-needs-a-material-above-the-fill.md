# A ripple needs a Material above the fill
> A tap ripple is painted on the nearest `Material` above it, so a card's opaque fill drawn over that `Material` hides it.

**Problem:** `InkWell` inside a `Container(color: …)` looks dead on press, while the same `InkWell` in a menu works. The splash is not drawn by the `InkWell`: it is handed to the closest `Material` ancestor, which paints it *under* its children. A card's fill is one of those children, so it covers the ripple.

**How:**
- Put the `Material` (type `transparency`) *inside* the card's decoration, around the content, so the ripple lands above the fill. We hold that in `PressableSurface` (ripple, clipped to the card's corners) and `PressableBox` (decoration, padding, constraints and ripple in one, laid out like a `Container`).
- `SolidCard` and `GlassEdge` hold a transparent `Material` themselves, so any button inside them shows its ripple.
- One splash and highlight colour in the theme gives every button and row the same press answer.

**In our code:** [pressable_surface.dart](../../apps/mobile/lib/core/design/components/pressable_surface.dart), [pressable_box.dart](../../apps/mobile/lib/core/design/components/pressable_box.dart), [pressable_box_test.dart](../../apps/mobile/test/core/design/components/pressable_box_test.dart).

**Watch out:** `Container` adds the border's width to its padding; a bare `DecoratedBox` does not, so swapping one for the other moves the content by the border width (the goldens caught it). A tiny round icon button clipped to a circle can cut its own icon: clip it to a rounded rectangle.

**Check yourself:** why not wrap the whole card in an `InkWell` from outside?
<details><summary>Answer</summary>The `Material` it paints on would still sit above the screen, under the card's fill, so the ripple stays hidden. The `Material` has to be below the fill's widget, that is, inside the card.</details>
