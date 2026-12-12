# Keep the tree shape, so a widget keeps its state
> Flutter matches the new widget tree to the old one by position and type. Wrap a child in something new, or take a wrapper away, and the child below it is built from scratch: its `State` is lost.

**Problem:** between rounds the battle host showed `Stack([gameScreen, holdStrip])`, but without a hold it returned `gameScreen` alone. When «نكمل» opened, the game screen moved one level down, so Flutter threw its `State` away and made a new one. Grid kept its board only in that `State`, so the round's result had an empty board under the result sheet.

**How:**
- The overlay always returns the same shape: `BattleHoldScope(child: Stack([child, if (strip != null) strip]))`. Adding the last child of a `Stack` never moves the first one.
- The battle host keeps the same wrapper (`PointsFlightOverlay → BattleHoldOverlay → game screen`) for a live round and for the last round's result, so the game screen survives `battle:completed`.
- A test plays a round to the end and checks the claimed name is still on the board.

**In our code:** [battle_hold_strip_overlay.dart](../../apps/mobile/lib/features/battles/arena/presentation/widgets/battle_hold_strip_overlay.dart), [battle_host_screen.dart](../../apps/mobile/lib/features/battles/arena/presentation/views/battle_host_screen.dart), [final_round_curtain_test.dart](../../apps/mobile/test/features/battles/arena/final_round_curtain_test.dart).

**Watch out:** a `switch` that returns different wrapper types per branch is the same trap. When two branches must keep the child alive, return the same wrapper type in both.

**Check yourself:** why does adding `if (strip != null) strip` as the *last* child of the `Stack` keep the game screen's state, while wrapping the game screen in a new `Padding` would not?
<details><summary>Answer</summary>Children of a multi-child widget are matched by index (or key) and type. The game screen stays at index 0 with the same type, so its element and `State` are reused. A new `Padding` changes the type at the game screen's old position, so the old subtree is unmounted.</details>
