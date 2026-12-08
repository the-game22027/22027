# Consume keyboard insets once
> Only one `Scaffold` or padding layer should subtract `viewInsets.bottom`, then remove it from `MediaQuery` for descendants.

**Problem:** `AppShell`'s `Scaffold` kept the default `resizeToAvoidBottomInset: true` (shrinking its body by the keyboard height) while its inner `MediaQuery(data: media.copyWith(...))` passed the outer `media`—which still had `viewInsets.bottom`—down to each tab. Every tab's `WorldScaffold` then added `Padding(bottom: keyboard)` a second time, clipping half the viewport like an invisible curtain over Discover's search results.

**How:**
- Set `resizeToAvoidBottomInset: false` on the outer shell `Scaffold` when inner screens (`WorldScaffold`) handle keyboard padding themselves so full-screen worlds stay stationary.
- Reduce `padding.bottom` by `viewInsets.bottom` (`max(0, navBarCovered - viewInsets.bottom)`) so tabs don't keep ghost nav-bar clearance above the keyboard.
- Wrap padded content in `MediaQuery.removeViewInsets(context: context, removeBottom: true, child: content)` once the inset is consumed.

**In our code:** [app_shell.dart](../../apps/mobile/lib/app/shell/app_shell.dart), [world_scaffold.dart](../../apps/mobile/lib/core/design/worlds/world_scaffold.dart), [app_shell_discover_keyboard_test.dart](../../apps/mobile/test/app/app_shell_discover_keyboard_test.dart).

**Watch out:** Standalone widget tests (`MaterialApp(home: TabScreen())`) miss outer-shell double insets—test keyboard layouts inside `AppShell` too.

**Check yourself:** why didn't `Scaffold`'s built-in `removeViewInsets` save `NetworkScreen`?
<details><summary>Answer</summary>Because `AppShell` captured `final media = MediaQuery.of(context)` outside `Scaffold` and re-injected `media.copyWith(...)` inside `Scaffold.body`, restoring the full `viewInsets.bottom` on top of an already-shrunk body.</details>
