# Keep a left-to-right token inside Arabic text
> `4-3-3` inside an Arabic sentence shows as `3-3-4`: the bidi algorithm lays the digit runs out right to left.

**Problem:** a formation, a score like `2-1` or a time like `10:00` embedded in Arabic text is reordered by the Unicode bidirectional algorithm.

**How:**
- A widget that is only the token: `Directionality(textDirection: TextDirection.ltr)` or `Text(textDirection: TextDirection.ltr)`.
- A token inside a longer string: wrap it in the isolate marks `⁦` (left-to-right isolate) … `⁩` (pop), so the rest of the line keeps its direction.
- Check it in the Arabic golden, not the English one: English never shows the bug.

**In our code:** `formatFormation` in [details_formatters.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/details_formatters.dart), the score in [match_hero_center.dart](../../apps/mobile/lib/features/home/presentation/widgets/details/match_hero_center.dart).

**Check yourself:** Why the isolate marks rather than `‎` (left-to-right mark)?
<details><summary>Answer</summary>A mark only nudges the neighbouring characters; an isolate treats the token as one left-to-right block and leaves the text around it alone.</details>
