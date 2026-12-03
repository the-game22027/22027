# Go back instead of pushing a copy
> When two screens open each other, `push` grows the stack for ever; return to the screen already open.

**Problem:** account opened settings with `push`, and settings opened account with `push`. A player could go round that pair as long as they liked, and every lap kept two more screens, with their providers and state, alive: a slow memory leak, and a back button that needs ten presses to leave.

**How:**
- `openOrReturnTo(location)` looks at the router's stack (`currentConfiguration.matches`). If the location is already open below, it pops back to it; otherwise it pushes.
- Use it wherever two screens can reach each other (account, settings, devices). Plain `push` stays right for a screen that cannot already be open.
- Test the lap, not one step: ten laps account → settings → account must leave a stack of two.

**In our code:** [open_or_return_to.dart](../../apps/mobile/lib/core/routing/open_or_return_to.dart) and its test.

**Watch out:** `go` replaces the whole stack and loses the back history; `pushReplacement` swaps only the top. Neither is wrong, but neither says "come back to the screen I came from".

**Check yourself:** why is a fix in only one of the two screens not enough?
<details><summary>Answer</summary>The loop needs both pushes. Fixing one side still lets the other grow the stack, so the same rule (use the helper) has to hold on both.</details>
