# Short-lived cache with one lookup
> Keep an answer in memory for a short time, and let readers that arrive together share one lookup.

**Problem:** `GET /v1/prediction-week` resolved the big teams (a JSONB scan over `teams` plus a standings read) on every request. At 300k players that is the same slow query thousands of times a minute for an answer that changes rarely.
**How:**
- Store the result and an `expiresAt` computed from the injected `Clock` (never `Date.now()`).
- Store the in-flight `Promise` too, so 100 requests during a miss start one query, not 100.
- Clear the pending promise in `finally`, so a failed lookup is retried, not remembered.
**In our code:** `OfferedMatchesService.findBigTeamIdsCached` in `apps/backend/src/modules/predictions/application/offered-matches.service.ts`, tested in `offered-matches.service.spec.ts` with a `FixedClock`.
**Watch out:** the cache is per instance, so two instances may differ for up to the TTL. That is fine for "who is a big team"; it is not fine for money or locks. Pick the TTL from how stale the answer may be.
**Check yourself:** why store the promise as well as the value?
<details><summary>Answer</summary>Without it, every request that arrives while the first lookup runs misses too (a cache stampede), so the TTL does not protect the database at the moment it is needed.</details>
