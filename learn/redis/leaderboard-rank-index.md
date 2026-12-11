# Leaderboard rank index
> A Redis sorted set per period answers "what is rank N?" in O(log N). Postgres remains the only copy that matters.

**Problem:** a rank of `1 + count(rows with more points)` reads hundreds of thousands of index entries, once per row on the page. At 300k players a single deep page does millions of those reads.

**How:**
- Score = `points`. The member is 66 bytes: biased tie-breaks, then the user id with every hex nibble flipped, so `ZREVRANGE` matches `points DESC, tiebreak_1 DESC, tiebreak_2 DESC, user_id ASC`.
- After the Postgres transaction commits, one Lua script per period removes that player's old member and `ZADD`s the absolute total. A retried job writes the same member again.
- `lb:ready:{periodId}` is set only by a rebuild that fills temporary keys and `RENAME`s them over the live ones. A reader who finds no ready key uses Postgres and asks for that rebuild.
- Equal points share a rank: `1 + ZCOUNT` of strictly higher scores, not `ZREVRANK`.

**In our code:** [rank-member.ts](../../apps/backend/src/modules/leaderboards/domain/rank-member.ts), [redis-leaderboard-rank-index.ts](../../apps/backend/src/modules/leaderboards/infrastructure/redis-leaderboard-rank-index.ts), `RebuildLeaderboardIndex` and `VerifyLeaderboardIndex`.

**Watch out:**
- `ZINCRBY` is not idempotent. A redelivered scoring job would double the points.
- Commit order is not Redis order. Two matches end together, job A commits 15, job B commits 35, then A reaches Redis last: the board shows 15. [SyncLeaderboardIndex](../../apps/backend/src/modules/leaderboards/application/sync-leaderboard-index.ts) takes a lock per period and reads the row again, so the last writer always has the newest total.
- A fallback must not touch what is broken. BullMQ's `add` waits for Redis, so asking for a rebuild while Redis is down would hang the request.
- Two `RENAME`s in a script, not one after the other from the app, so a reader never sees the new set with the old member hash.

**Check yourself:** why encode the tie-break in the member instead of packing it into the score?
<details><summary>Answer</summary>A Redis score is a float. Packing points and two tie-breaks into it loses integers. The member is a string, so the order is exact and the score stays the real points for `ZCOUNT`.</details>
