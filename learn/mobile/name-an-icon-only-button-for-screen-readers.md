# Name an icon-only button for screen readers
> A button that shows one glyph needs a spoken name that says what it does.

**Problem:** a screen reader says "ع, button", which tells the player nothing.
**How:**
- Wrap it in `Semantics(button: true, label: …)` with `excludeSemantics: true` to hide the glyph.
- Say the current state and the action ("Language: English. Tap to switch to Arabic").
- Excluding the child also drops its tap, so pass `onTap` to `Semantics`.
- Keep the touch target at least 44 px, whatever the glyph's size.

**In our code:** [glass_circle_button.dart](../../apps/mobile/lib/core/design/components/glass_circle_button.dart), [app_language_button.dart](../../apps/mobile/lib/core/widgets/app_language_button.dart).
**Watch out:** the name goes in the ARB files too, never hard-coded.
**Check yourself:** why is a `Tooltip` alone not enough?

<details><summary>Answer</summary>It needs a long press to be seen, and it names the control only if its semantics are not excluded.</details>
