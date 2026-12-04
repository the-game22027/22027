# Replace the whole set on every sync
> When a provider sends "the list as it is now", store exactly that list: delete the old rows and insert the new ones in one transaction.

**Problem:** match events and team stats change while a match is live, and a provider can also take one back (a VAR-cancelled goal). Upserting row by row leaves the cancelled goal in the database forever.

**How:**
- In one transaction: `DELETE FROM match_events WHERE match_id = $1`, then insert the provider's list with a `sort_order`.
- Rows with a natural key that only change value (ratings on `match_squad_players`) can be upserted instead.
- Stop asking once the data is final: `matches.facts_final_at` is set by the last call after the final whistle.
- Provider data that is not a change of the match (head-to-head) is written without bumping `matches.updated_at`.

**In our code:** [prisma-match-facts.repository.ts](../../apps/backend/src/modules/football/infrastructure/prisma-match-facts.repository.ts), [match-facts-sync.service.ts](../../apps/backend/src/modules/football/application/match-facts-sync.service.ts), `09-match-details.md` §4-5.

**Check yourself:** Why not upsert events by (match, minute, player)?
<details><summary>Answer</summary>A removed event would never be deleted, and two events can share minute and player (two yellow cards).</details>
