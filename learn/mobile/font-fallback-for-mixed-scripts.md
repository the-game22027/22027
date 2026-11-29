# Font fallback for mixed scripts
> A text style names one font. When a character is missing from it, Flutter needs a fallback, or the character shows as an empty box (tofu).

**Problem:** numbers use Oswald (`context.matchText.digits`), but some numbers come with Arabic words: "+3 نقطة", "لغم 1". Oswald has Latin letters and digits only, so the Arabic letters became empty boxes ("+3 □□□□"). The design canvas looked right because a browser falls back to the next font on its own. The golden tests of لغم showed the boxes before any player did.

**How:**
- `TextStyle.fontFamilyFallback` lists the fonts to try, in order, for each character the main font lacks: `fontFamily: 'Oswald', fontFamilyFallback: ['ReadexPro']`.
- Digits still come from Oswald; only the missing letters come from Readex Pro, so one line mixes both fonts the way the canvas does.
- Set it once on the shared style in `lib/core/design/`, not with `copyWith` in each widget, so every screen gets it.

**In our code:** [match_typography.dart](../../apps/mobile/lib/core/design/match_typography.dart) (`digits`), [mines_bury_slots_card.dart](../../apps/mobile/lib/features/battles/games/mines/presentation/widgets/mines_bury_slots_card.dart) ("لغم 1"), [mines_result_view.dart](../../apps/mobile/lib/features/battles/games/mines/presentation/widgets/mines_result_view.dart) ("+3 نقطة").

**Watch out:**
- On a phone the system may find some font with the letter, so the bug can hide on one device and show on another. Tests use only the fonts you bundle, so goldens show it every time.
- Look at a new golden before you commit it: `--update-goldens` writes whatever is drawn, boxes included.

**Check yourself:** after adding the fallback, why did only two mines goldens change and none of the other screens?
<details><summary>Answer</summary>Every other text in the digits style was digits only, which Oswald has, so nothing was drawn differently. Only the two texts with Arabic letters used the fallback.</details>
