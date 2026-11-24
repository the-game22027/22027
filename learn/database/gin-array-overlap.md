# GIN array overlap (`&&`)
> One query asks "does any of these 30 words name a player?": `search_forms && ARRAY[...]` uses the GIN index once for the whole list.

**Problem:** an IMPOSTER clue like "plays for real madrid" has 9 word runs of one to three words. Asking the database once per run is 9 round trips per clue, and each one costs a few milliseconds while the player waits.

**How:**
- `a && b` is true when two arrays share at least one element. With a GIN index on the column it finds the rows holding any of the values, without reading the table (see [gin-index-array-contains](gin-index-array-contains.md) for `@>`, "holds all of").
- Build the candidates in the application (`listWordRunsInMatchingForm`), send them as one array parameter, get one answer.
- Single name words live in a JSON column, so they are checked with `EXISTS (... jsonb_array_elements ...)` on the few rows already limited by `kind` and `status`.

**In our code:** room topics (`q.topics && $topics`, `buildPlayableContentCondition`, P8c) and `findPlayerNamedByAnyRun` in [prisma-question-read.repository.ts](../../apps/backend/src/modules/question-bank/infrastructure/prisma-question-read.repository.ts), [name-normalizer.ts](../../apps/backend/src/modules/question-bank/domain/name-normalizer.ts).

**Watch out:**
- The `OR` with the JSON check can stop Postgres from using the index for the second branch; measure it with `EXPLAIN` if clues get slow.
- `&&` needs both sides in the same normalized form, or nothing matches (07 §5.7).

**Check yourself:** why one query with `&&` and not a loop of `= ANY(...)` checks?
<details><summary>Answer</summary>The loop is one network round trip per candidate, and `= ANY(search_forms)` cannot use the GIN index; `&&` does both jobs at once.</details>
