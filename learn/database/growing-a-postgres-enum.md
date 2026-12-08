# Growing a Postgres enum
> Adding values to an enum is safe and quick; removing or renaming one is not.

**Problem:** ONE_TWO's pass types are a Postgres enum (`link_pass_type`). Nine new types from finals had to fit in it.

**How:**
- `ALTER TYPE "link_pass_type" ADD VALUE 'BEAT_IN_FINAL';` adds a value without rewriting the table: old rows stay as they are.
- A new value cannot be **used** in the same transaction that adds it (Postgres before 12 also refused it inside a transaction), so the migration only adds values; the import that uses them runs afterwards.
- Removing a value has no `DROP VALUE`: you create a new type, convert the column and drop the old type. So add values only when you mean to keep them.
- The same list lives in three places that must agree: the Prisma schema (`enum LinkPassType`), the domain constant (`PASS_TYPES`) and the battle config (`passTypes`). A test on each side and the import's validation catch a mismatch.

**In our code:** [migration](../../apps/backend/prisma/migrations/20261207150000_one_two_final_pass_types/migration.sql), [link-graph.ts](../../apps/backend/src/modules/question-bank/domain/link-graph.ts), [question-bank.prisma](../../apps/backend/prisma/schema/question-bank.prisma).

**Check yourself:** why is an enum a good fit for pass types but a bad one for, say, competition names?
<details><summary>Answer</summary>Pass types change only with the code that understands them, and rarely. Competition names grow with the data every season; a table (or plain text) takes new rows without a migration.</details>
