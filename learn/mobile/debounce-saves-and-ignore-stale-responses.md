# Debounce a save and ignore stale responses
> Wait until the user stops, send once, and never let an older answer overwrite a newer pick.

**Problem:** a +/- stepper that saves on every tap sends many requests; they can finish out of order, so an old answer replaces the newest pick, and a failure is lost without a word.
**How:**
- Update the screen at once (optimistic), then start a per-item `Timer`; every new tap cancels and restarts it.
- When the timer fires, number the request. When the answer comes back, drop it if a newer timer or request exists.
- Failure: keep the user's value and publish the error; the screen shows a top notice.
- Cancel every timer in `ref.onDispose`.
**In our code:** `matches_hub_view_model.dart` (`predictionSaveDebounce`, `_savePick`), `prediction_notices.dart`, test `matches_hub_save_test.dart`.
**Watch out:** the debounce time is a named constant, not a magic number; the "saved" toast now means the server confirmed, not that a tap happened.
**Check yourself:** why is checking only "is a timer pending" not enough to drop a stale response?
<details><summary>Answer</summary>The older request may already have left (no timer) when the newer one is sent; only a request number tells which answer is the latest.</details>
