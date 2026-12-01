# Test a room with one device per player
> A hidden-information game can only be checked with several real players at once: one provider container, one socket and one account each.

**Problem:** the live checks play one account against a bot. A room game (`EXCLUSIVE`) has no bots, and its main promise (nobody sees another player's entries before the reveal) needs three accounts that each hold their own copy of the battle.

**How:**
- `signInFreshLivePlayer` gives each seat its own `ProviderContainer`, so its own token, socket and `battleSessionProvider` ([live_room.dart](../../apps/mobile/test_live/support/live_room.dart)).
- The host creates the room, the others join with its code, the host starts it, everyone marks ready. The test then drives each seat through the app's real actions (`session.exclusive.writeName`, …).
- Hit and clash need real names, so this one test reads the bundle the server imported ([exclusive_answer_key.dart](../../apps/mobile/test_live/support/exclusive_answer_key.dart)). The server still judges every entry.
- Asserting privacy: after writing, each seat's round holds only its own entries, and a resync (a dropped socket, then `battle:resync`) brings back the same ones.

**Watch out:** a stale REST client breaks the app before the socket does. The generated `createRoom` enum had no `EXCLUSIVE`, so the room could not even be created until the client was regenerated from the backend's contract.

**Check yourself:** why does the test not expect `NO_READ_LEFT` for a second read?
<details><summary>Answer</summary>With one read per round and one read slot, a second read only re-aims the first one. The rule refuses a read only when it would be a second one in another slot.</details>
