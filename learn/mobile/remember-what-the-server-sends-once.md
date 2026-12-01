# Remember what the server sends once
> Some facts reach the app only in an ack, never again in a snapshot. If the screen needs them later, it keeps them itself, and says what it does when they are lost.

**Problem:** in الخيط the server judges your answer and replies `RIGHT` in the ack of `thread:answer`. The next `thread:progress` brings your new room, not the name you got right. Yet `ThreadPlay` shows "خيطك: برشلونة ← راكيتيتش", and the reveal tags the room you jumped.

**How:**
- `ThreadRoundMemory` (one per round, in the screen's state) stores the text you sent for each room the server judged right, your wrong answers (for the 3, 6, 9 s ladder) and the room your jump skipped.
- It holds only your own input and the server's verdict on it. The app never decides right or wrong.
- The rival's lockouts come from `thread:locked`, which everyone receives, so they live in the reducer (`ThreadRound.lockedUntilByParticipant`), not in screen memory.
- After a reconnect the memory is empty. The path then shows room numbers instead of names. That is the honest fallback, because the snapshot does not carry the names.

**In our code:** `games/thread/presentation/widgets/thread_feed.dart` (`ThreadRoundMemory`), `views/thread_screen.dart` (`_answer`), `domain/reducers/thread_reducer.dart`.

**Watch out:** do not put screen memory in the domain round. A resync replaces the round with the snapshot, and the reducer must stay a pure function of server events.

**Check yourself:** why does the feed line count wrong answers from the acks instead of reading `wrongAnswersByParticipant` from the round?
<details><summary>Answer</summary>The ack and the `thread:locked` event can arrive in either order. The ack is the reply to this send, so the count it gives is always the one for this answer.</details>
