# Widget tests run frames only when you pump
> In a widget test nothing rebuilds by itself: `setState` marks the screen dirty, and the next `pump` draws it.

**Problem:** the password screens turn the main button on only when both fields have text. A test typed both fields and tapped at once, and nothing happened: the button it tapped was still the disabled one from the last frame.

**How:**
- `tester.enterText` changes the controller; our listener calls `setState`. That only *schedules* a rebuild.
- `await tester.pump()` runs one frame, so the button is rebuilt with `onPressed` set. Then `tap` hits the enabled one.
- `pumpAndSettle()` keeps pumping until no frames are scheduled (spinners, animations). Use it after an action whose result you check.
- Real network work (Dio) does not run on the test's fake clock. Screen tests here override the repository with a fake (`authRepositoryProvider.overrideWithValue`), never the HTTP layer.

**In our code:** `fillAndSubmit` in [password_screens_test.dart](../../apps/mobile/test/features/account/presentation/password_screens_test.dart).

**Check yourself:** a test calls `setState` in a listener and then reads `tester.widget<AccentButton>(...).onPressed`. Why is it still null?
<details><summary>Answer</summary>No frame has run since `setState`, so the widget tree still holds the old `AccentButton`. One `pump()` rebuilds it.</details>
