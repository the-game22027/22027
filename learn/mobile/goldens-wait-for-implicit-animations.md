# A golden is taken mid-animation unless you wait
> `Material`, `AnimatedContainer` and ink splashes animate on their own. One `pump()` shows the first frame, not the end.

**Problem (2026-11-30):** the rock-paper-scissors card was lit in code, yet its golden showed a plain border and a grey wash. `Material` tweens a new `shape` over 200 ms, and the tap's ink highlight was still fading.

**How:**
- After the tap that changes the look, pump the time the animations need: `await tester.pump(const Duration(seconds: 1))`.
- Do not use `pumpAndSettle` on a battle screen: a server-clock countdown ticks forever, so it never settles.
- Read the golden image before you commit it. The test passes either way, because `--update-goldens` writes whatever was on screen.

**In our code:** [first_mover_view_test.dart](../../apps/mobile/test/features/battles/arena/first_mover_view_test.dart), [rps_choice_card.dart](../../apps/mobile/lib/features/battles/arena/presentation/widgets/rps_choice_card.dart).

**Check yourself:** a golden of a screen with `ServerClockTicker` hangs. Why?
<details><summary>Answer</summary>`pumpAndSettle` waits until no frame is scheduled, and the ticker's periodic timer schedules one every 250 ms. Pump fixed durations instead.</details>
