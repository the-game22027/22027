# Tight constraints: why a box ignores its child's size
> A parent passes constraints down, the child picks a size inside them. A tight constraint leaves no choice.

**Problem:** two bugs on 2026-11-30. An icon of size 20 filled the whole 44 point disc, and a lit-border card left its fill shrunk to the text while the border took the full tile.

**How:**
- `SizedBox.square(dimension: 44, child: icon)` gives the icon *tight* 44×44 constraints, so `size: 20` is ignored. `Center` loosens them: the icon may be anything up to 44, and picks 20.
- `Stack` gives its non-positioned children *loose* constraints by default (`StackFit.loose`). In an `Expanded` tile the stack is 90 wide, but the fill inside may shrink to its content. `StackFit.passthrough` hands the stack's own constraints to the child, so the fill stretches like the stack.
- `Positioned.fill` layers (the lit border) always take the stack's size.

**In our code:** [world_icon_button.dart](../../apps/mobile/lib/core/design/components/world_icon_button.dart) (`Center` around the icon), [glass_edge.dart](../../apps/mobile/lib/core/design/components/glass_edge.dart) (`StackFit.passthrough`).

**Watch out:** a golden shows these bugs at once, while a widget test that only finds text passes. Look at the golden of every changed component.

**Check yourself:** `Container(width: 100, height: 100, child: Container(width: 20, height: 20, color: red))` inside a `Center`. How big is the red box?
<details><summary>Answer</summary>100×100. The outer container makes tight 100×100 constraints for its child. Put an `Align` or `Center` around the red box to get 20×20.</details>
