# Undo a step that already happened
> When one action spans two systems (Redis and Postgres), do the cheap claim first and undo it if the next step refuses.

**Problem:** joining a room must hold two things at once: the player's one-activity guard in Redis (`act:{userId}`, so they cannot also queue or play elsewhere) and their member row in Postgres. One transaction cannot cover both systems.

**How:**
- **Claim first, then decide.** `joinRoom` takes the Redis guard `ROOM:<roomId>` with `SET NX` before it opens the transaction. If the guard is taken, the player is busy and nothing in Postgres was touched.
- **Undo on refusal.** If the locked transaction refuses (room full, not in the lobby, a block), the `catch` releases the guard it just took. That release is the "compensating action": the opposite of a step that already succeeded.
- **Release only what is yours.** `releaseActivity(userId, ROOM:<roomId>)` deletes the key only if it still holds that value, so a late undo can never wipe a newer activity.
- **Same shape for starting a battle:** the room is marked `IN_BATTLE` and committed (that is what stops a double start), then the battle is created. If creating it fails (no playable questions), `returnToLobby` puts the room back.

**In our code:** `joinRoom`, `createRoom` and `startBattle` in [room.service.ts](../../apps/backend/src/modules/battles/application/room.service.ts); the guard in [redis-activity-guard.ts](../../apps/backend/src/modules/battles/infrastructure/redis-activity-guard.ts).

**Watch out:** a crash between the step and its undo leaves the claim behind. That is why claims expire or are swept at boot (matchmaking clears queue activities on start); an undo in a `catch` covers errors, not power cuts.

**Check yourself:** why claim the Redis guard before the Postgres transaction, and not after it commits?
<details><summary>Answer</summary>After commit, a failed claim would leave a member row for a player who is busy elsewhere, and undoing a committed row needs a second transaction. Claiming first makes the expensive step the one that never has to be undone.</details>
