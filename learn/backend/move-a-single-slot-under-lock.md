# Moving a single slot under a lock (the weekly double)
> "One per week" is a row with a primary key, locked while you decide whether it may move.

**Problem:** each player has one double per week (DEC-104). Two submits from two phones can set it on two matches at once, and the double may not leave a match that has already kicked off.

**How:**
- One row per `(user_id, week_starts_at)`: the primary key makes "one per week" a database fact.
- `SELECT … FOR UPDATE` the row. None yet? `INSERT … ON CONFLICT DO NOTHING`; if that inserted 0 rows, another request won the race, so select `FOR UPDATE` again and continue as a move.
- Before moving, check the old match with the **database clock** (`kickoff_at <= now()`) under `FOR SHARE`, like the kickoff lock, so its kickoff cannot change while you decide.
- The week comes from the leaderboards period calendar, the only place that knows time zones.

**In our code:** `putDoubleOn` in [predictions.facade.ts](../../apps/backend/src/modules/predictions/application/predictions.facade.ts), the queries in [prisma-prediction.repository.ts](../../apps/backend/src/modules/predictions/infrastructure/prisma-prediction.repository.ts), the race test in `test/integration/prediction-week.int-spec.ts`.

**Check yourself:** why is `FOR UPDATE` alone not enough when the week has no row yet?
<details><summary>Answer</summary>There is nothing to lock: both requests see no row and both try to insert. The primary key lets only one insert win; the loser must re-read (and lock) the winner's row.</details>
