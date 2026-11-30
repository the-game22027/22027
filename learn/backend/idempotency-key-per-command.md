# One idempotency key covers one command
> A client message id stops a duplicate from being processed twice, so everything saved for a command shares that id: save many rows from one command and they collide.

**Problem:** in EXCLUSIVE the reveal runs when the last player locks in, and it saves one action per entry of every player. Each row was stamped with the lock's `clientMsgId`, and `(participant_id, client_msg_id)` is unique. A player with two entries made the second insert fail. No error reached the app: the lock never got its ack.

**How:**
- The unique index on `(participant_id, client_msg_id)` is the duplicate guard (a retried command is answered from the stored ack, not run twice).
- A row that belongs to no single command, such as a timeout or a reveal entry, is saved with a null id. The column is nullable, and nulls never collide in a unique index.
- `recordRoundAction` in `live-battle.ts` decides which kinds are command-less.

**In our code:** `recordRoundAction` in [live-battle.ts](../../apps/backend/src/modules/battles/application/live-battle.ts), and the test `EXCLUSIVE in a room of three` in [rooms.e2e-spec.ts](../../apps/backend/test/e2e/rooms.e2e-spec.ts).

**Watch out:** an exception inside a timer is swallowed, an exception inside a command loses the ack. The same bug looked fine when the round ended by timeout and hung when it ended by a command. Test both ways of ending a round.

**Check yourself:** why is a null id safe here, but a random id would not give the same duplicate protection?
<details><summary>Answer</summary>The reveal is not a client message, so there is nothing to deduplicate: the engine runs it once because the round state moves to REVEALING. A random id would only hide the missing key behind a value nobody can retry.</details>
