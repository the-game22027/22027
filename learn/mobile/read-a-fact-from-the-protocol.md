# Read a fact from the protocol, don't invent one
> When the server does not send a field, the app may still know it, if the protocol's own rules make it certain. That is reading, not deciding.

**Problem:** `OneTwoPlay` shows a "لاعب" or "نادي" chip on the ball. `oneTwo:offer` sends the ball as an `EntityRef` (id and name), with no kind.

**How:**
- `08` §15.4 fixes it: seeds are always players, and only a `SCORED_AGAINST` return ("a club he scored against") names a club.
- So `OneTwoRound.isBallClub` is `chain.last.passType == 'SCORED_AGAINST'`. It is a pure function of what the server sent, and the reducer stays untouched.
- Compare that with things the app must never compute: whether an answer is right, who won the rally, or how many names are left. Those are the server's judgement, and they change with data the app never sees (the link graph).

**In our code:** `games/one_two/domain/models/one_two_round.dart` (`isBallClub`), `presentation/widgets/one_two_ball_card.dart`.

**Watch out:** a derived fact is only as safe as the rule behind it. If a new pass type ever names a club, this getter must change with it. That is why it sits next to the model and cites §15.4, so a reviewer finds it.

**Check yourself:** why not count the rallies won from the `scores` the bar shows?
<details><summary>Answer</summary>`scores` are battle points from the scoring rule set. "انت متقدم 2-0" counts rallies, which come from each reveal's `winnerIds`.</details>
