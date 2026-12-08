# A box without a child has no height
> In a `Row`, children get a loose height; an empty `DecoratedBox` takes the smallest size it may, zero.

**Problem:** the head-to-head tally bar (`SizedBox(height: 8)` > `Row` > `Expanded` > `DecoratedBox`) never showed. `Expanded` fixes the width only. The `Row` lets each child be *up to* 8 tall, and a `DecoratedBox` with no child picks the smallest size allowed: 0. Nothing failed, nothing was drawn.

**How:**
- `crossAxisAlignment: CrossAxisAlignment.stretch` on the `Row` makes each child exactly as tall as the row (tight height).
- Or give the box a child with a size (`SizedBox.expand()`), or a fixed `height`.
- Golden tests catch this kind of silent bug; a widget test that only finds the widget does not.

**In our code:** [head_to_head_card.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/head_to_head_card.dart) (the bar), [head_to_head_parts.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/head_to_head_parts.dart) (`TallySegment`).

**Check yourself:** why did the same segment look fine inside a `Column` with a fixed width elsewhere?
<details><summary>Answer</summary>Because there the parent gave it a tight size on both axes; a box only shrinks to zero on an axis where it is allowed to.</details>
