# Partial index for the live rows
> An index with a `WHERE` clause that holds only the rows a query reads.

**Problem:** the outbox keeps every published event forever, but the publisher reads only the few unpublished ones. A normal index also holds millions of finished rows: more disk, more cache, slower writes.
**How:**
- `CREATE INDEX ... ON outbox_events (available_at, id) WHERE published_at IS NULL`.
- The planner uses it only when the query's `WHERE` implies the index's `WHERE`.
- When a row is published it leaves the index, so the index size follows the backlog, not the history.
**In our code:** `prisma/migrations/20261211150000_hardening_indexes/migration.sql`; the claim query is in `shared/infrastructure/outbox/outbox.publisher.ts`.
**Watch out:** Prisma cannot declare partial indexes, so they live in SQL only and the schema carries a comment instead of `@@index`. Also add composite indexes with the sort column (`home_team_id, kickoff_at`) when the query orders by it.
**Check yourself:** why does `WHERE published_at IS NULL` in the query matter?
<details><summary>Answer</summary>Without that predicate the planner cannot prove the partial index covers every wanted row, so it ignores the index.</details>
