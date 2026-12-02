# Show each player their own truth
> In a hidden-role game the server sends each player a different `round:start`. The screen shows what this player was sent, and never fills a gap from what others might know.

**Problem:** in المندس everyone but the imposter gets the secret footballer; the imposter gets `isImposter: true` and no `secret` at all (`08` §18.3). Votes are hidden until the reveal: `imposter:voted` says only *that* someone voted.

**How:**
- `ImposterRound.secret` is null for the imposter, and the screen reads `isImposter` to show "إنت المندس" instead. Nothing in the app could recover the name, because it never arrived.
- The vote panel counts `votedParticipantIds` and ticks those seats on the `RoomBar`; whom they voted for appears only from `imposter:revealed`.
- Your own vote is kept from the server's ack (`voteFor` replaces the round with `yourVote`), since no event tells you back.
- A wrong last guess shows "غلط" only: the reveal carries no typed text.

**In our code:** `games/imposter/domain/models/imposter_round.dart`, `presentation/widgets/imposter_live_panel.dart`, `imposter_vote_panel.dart`, `imposter_result_card.dart`.

**Watch out:** golden fixtures for the imposter must build the round with `secret: null`. A fixture that fills it would test a state the server never sends.

**Check yourself:** why does the server refuse *any* player's name in a clue, not only the secret's?
<details><summary>Answer</summary>If only the secret were refused, a refusal would tell the imposter the name they typed is the secret.</details>
