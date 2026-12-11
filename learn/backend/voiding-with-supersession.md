# Voiding with supersession

> Take points back by marking the ledger rows as replaced, and keep the rows.

**Problem:** a cancelled match already put points on the board. Deleting the rows loses the history, and a second "subtract 10" doubles the correction when the job runs twice.

**How:**

- One transaction voids the predictions and sets `superseded_at` on their current `PREDICTION_SCORE` and `PREDICTION_MOTM` rows.
- The same transaction writes `PointsRecorded`. The board recomputes from rows that are not superseded, so the points disappear.
- Doing it again updates nothing and publishes nothing: the rows are already superseded.
- Scoring and voiding take the same per-match lock, and scoring only reads `ACTIVE` predictions.

**In our code:** [void-prediction-points.ts](../../apps/backend/src/modules/points/application/void-prediction-points.ts), [void-match-predictions.ts](../../apps/backend/src/modules/predictions/application/void-match-predictions.ts), the voiding cases in [prediction-voiding.int-spec.ts](../../apps/backend/test/integration/prediction-voiding.int-spec.ts).

**Watch out:** a postponed match is voided only after N days (`PREDICTION_VOID_AFTER_DAYS`), using the database clock. A rescheduled match is `SCHEDULED` again, so the sweep leaves it.

**Check yourself:** why not store a negative "void" entry instead of superseding?
<details><summary>Answer</summary>The board sums current rows. Supersession removes the old points from that sum and keeps them for audit. A negative entry needs its own idempotency key, or a retry subtracts twice.</details>
