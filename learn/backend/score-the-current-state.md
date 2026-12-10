# Score the current state, keyed by version
> A scoring job reads the latest state itself and writes absolute results stamped with that state's version.

**Problem:** a result is corrected from 2-1 to 1-1 while the first scoring job still runs. If each job applies the
event it was given ("add 10 points"), late, repeated or reordered events leave the wrong total.

**How:**
- The event only says *which* match changed; the job asks the owner (`FootballQuery`) for its current score and `result_version`.
- Write absolute rows keyed by (prediction, result version): a rerun overwrites the same row with the same values.
- Ledger entries carry the version as `source_revision`; writing version 2 supersedes the current entries of version 1.
- Leaderboards recompute sums from the ledger, so they follow without any "undo".

**In our code:** `ScoreMatchPredictions` in [score-match-predictions.ts](../../apps/backend/src/modules/predictions/application/score-match-predictions.ts), `RecordPredictionPoints` in [record-prediction-points.ts](../../apps/backend/src/modules/points/application/record-prediction-points.ts), design in [03 §1.7](../../docs/architecture/03-workflows.md).

**Watch out:** keep the rule set fixed per match (the first scoring's), or a rule change would quietly rescore old matches.

**Check yourself:** why ignore the score inside the `MatchResultCorrected` payload?
<details><summary>Answer</summary>Events can arrive out of order. Reading the current state means whichever job runs last scores the newest result, no matter which event woke it up.</details>
