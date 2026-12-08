# Test commands on a live session, not a frozen state
> A screen built from a hand-made `BattleState` can be drawn, but its buttons cannot reach the server.

**Problem:** the مضروبة "refused lie" golden showed «موصلتش» instead of "It has to be a Real Madrid player". The test drew `ForgedScreen` from a frozen `BattleState`, so the session behind it had no battle: `sendRoundCommand` answered `NO_ROUND` before the fake socket ever saw the command.

**How:**
- Frozen state is right for **looks**: one golden per artboard state, no events, no timing.
- Anything that **sends** (a tap that forges, accuses, uses the lens) needs a real session: feed it `battle:found`, `round:start` and the game's events through the fake socket, then render the screen from `battleSessionProvider`.
- Script the server's answer with `harness.socket.answerCommand`, then check both the command sent (`sentCommands.last`) and what the screen shows.

**In our code:**
- [forged_live_harness.dart](../../apps/mobile/test/features/battles/games/forged/forged_live_harness.dart): `pumpLiveForgedScreen` and `startForgedSampleRound`.
- [forged_screen_golden_test.dart](../../apps/mobile/test/features/battles/games/forged/forged_screen_golden_test.dart): six states frozen, the refusal live.
- [session_command_sending.dart](../../apps/mobile/lib/features/battles/engine/presentation/view_models/session_command_sending.dart): the `NO_ROUND` guard.

**Watch out:**
- A frozen test that taps a button can still pass: it just tests the "not connected" path you did not mean to test. Assert on the text the server's answer should produce.
- Widgets below the fold need `tester.ensureVisible` before `tap`.

**Check yourself:** why does the app refuse to send a round command when it has no current round, instead of letting the server refuse it?

<details><summary>Answer</summary>Every round command carries `roundNo`, and the app only knows it from the current round. Without one it has nothing valid to send, so it answers locally and never puts a guessed round number on the wire.</details>
