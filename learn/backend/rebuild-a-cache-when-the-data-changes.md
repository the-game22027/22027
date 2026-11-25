# Rebuild a Cache When the Data Changes
> Keep an expensive structure in memory, and check a cheap version number to know when to rebuild it.

**Problem:** `HIGH_PRESS` deals cards with bitwise ANDs over every player's facts (55,000 rows in dev). Reading them from Postgres on every turn is slow; keeping them in memory forever is wrong, because `questions:import` runs in **another process** (the CLI) and the API would keep the old facts until a restart.

**How:**
- Build the structure once: `PlayerFactsQuery` turns the rows into `PressFactsIndex`, one `Uint32Array` mask per card.
- Store it with the **version** it was built from: the id of the latest import batch.
- Before each round, ask for the version only (one tiny query). Same version → use the cache. New version → rebuild.
- Cache the **promise**, not the result, so two rounds starting at once share one rebuild instead of running two.

**In our code:** `loadPressFactsIndex` in [player-facts.query.ts](../../apps/backend/src/modules/question-bank/application/player-facts.query.ts); the index itself in [press-facts-index.ts](../../apps/backend/src/modules/question-bank/domain/press-facts-index.ts).

**Watch out:**
- Check the version at a safe moment (a round start), not in the middle of a round: a round must never mix two imports.
- A failed rebuild must not stay cached: clear the promise on error, so the next round tries again.

**Check yourself:** Why is the version the import batch id, not the time of the last change to `player_facts`?
<details><summary>Answer</summary>Any import can change who fits a card, even one without press files: a catalog that hides a player removes them from the facts the index loads (only active players count).</details>
