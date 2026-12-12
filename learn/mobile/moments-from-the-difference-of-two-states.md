# Moments from the difference of two server states
> A haptic or an animation that marks an event plays when the state changes, not when it is built. Compare the round before and after an update; never fire it from `build`.

**Problem:** a Vault leak, my wrong code and the rival's miss all arrive as new server state. A widget rebuilds many times per second (the clock ticks), so a haptic called from `build` would buzz on every rebuild.

**How:**
- `findVaultFeedback(before, after, me)` is a pure function: it returns the moments between the old and the new round (a new leak, a new `lockedUntil`, more tries by the rival). Unit tested, no widgets.
- The screen calls it in `didUpdateWidget`, which runs once per new state, and plays one haptic per moment.
- Animations that need no haptic follow the same idea with a key: `PopIn(key: ValueKey(rivalTries))` replays only when the count changes; `ShakeOnSignal(signal: lockedUntil)` shakes only for a new lockout.
- Across two rounds, or on the first build, nothing fires: a reconnect must not replay old news.

**In our code:** [vault_feedback.dart](../../apps/mobile/lib/features/battles/games/vault/presentation/view_models/vault_feedback.dart), [vault_screen.dart](../../apps/mobile/lib/features/battles/games/vault/presentation/views/vault_screen.dart), the same pattern in Buzz's [buzzer_feedback.dart](../../apps/mobile/lib/features/battles/games/reveal/presentation/view_models/buzzer_feedback.dart).

**Watch out:** the moment is read from server facts only (the ack's `lockedUntil`, `vault:leak`). The app never guesses that a code was wrong.

**Check yourself:** why is the rival's wrong try compared by count, not by "an event arrived"?
<details><summary>Answer</summary>The widget sees states, not events, and the same state can be rebuilt many times. A count that grew is a fact about two states, so it fires exactly once per real try.</details>
