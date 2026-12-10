# Stop a slow run from overwriting a newer one
> Serialize runs of the same key with an advisory lock, and let a run give up when a newer version is already written.

**Problem:** run A scores version 1, run B scores version 2. If B finishes first and A commits after it, A's version 1
points become current again: two correct jobs, a wrong result.

**How:**
- Each page transaction starts with `pg_advisory_xact_lock(hashtext('predictions:score:' || matchId))`: pages of two runs never interleave.
- Under the lock, read the newest version already scored for the match. Newer than mine → stop and return `STALE`.
- The newer run owns the points; the older one changes nothing.

**In our code:** `waitForOtherScoringOfMatch` and `findNewestScoredResultVersion` in [prisma-prediction-score.repository.ts](../../apps/backend/src/modules/predictions/infrastructure/prisma-prediction-score.repository.ts); the STALE case in [prediction-scoring.int-spec.ts](../../apps/backend/test/integration/prediction-scoring.int-spec.ts). Related: [advisory-locks](advisory-locks.md), [out-of-order-updates](../backend/out-of-order-updates.md).

**Watch out:** the check must run inside the same transaction as the writes, after taking the lock; checking first and writing later reopens the race.

**Check yourself:** why not just rely on the ledger's unique key?
<details><summary>Answer</summary>The unique key stops the same version being written twice. It cannot tell that version 1 arrived after version 2; only a version comparison under a lock can.</details>
