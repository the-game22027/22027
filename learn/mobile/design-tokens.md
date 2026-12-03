# Design tokens
> Name every colour, space and text style once, and let screens use the names, never the raw values.

**Problem:** copy `#FFB21A` and `padding: 16` into 40 screens and a design change becomes 40 edits, three agents drift apart, and nobody can tell a deliberate shade from a typo.

**How:**
- Constants for what never changes with the theme: `NightMatchColors.accent`, `MatchSpacing.screenGutter`, `MatchRadius.card`.
- A `ThemeExtension` for text styles (`context.matchText.headline`), because text has to follow the theme and the user's text scale.
- Components on top of the tokens (`AccentButton`, `SolidCard`), so a screen rarely touches tokens at all.
- A test that fails on `Color(0x…)` or `fontFamily:` outside `lib/core/design/`: the rule holds even when nobody reviews.

**In our code:** [lib/core/design/](../../apps/mobile/lib/core/design/), the rule in [design_tokens_test.dart](../../apps/mobile/test/architecture/design_tokens_test.dart), the decision in [ADR-0030](../../docs/adr/0030-mobile-ui-foundation.md).

**Watch out:** a token named after its look (`amber`, renamed `accent` by ADR-0035) breaks when the look changes; name it after its job when you can (`warningStrip`, `muted`). And do not tokenize one-off values a single artboard uses: that is noise.

**Check yourself:** why are colours constants here but text styles a theme extension?
<details><summary>Answer</summary>The app has one dark look, so a colour lookup through the theme would buy nothing. Text must respond to the theme's text scale and locale, which only flows through `Theme`.</details>
