# Lazy offering: rows that only grow
> Decide once, on first read, and never take it back; then it does not matter which request comes first.

**Problem:** which matches can be predicted depends on rules that change over time (the top 6 of the table). A match offered on Wednesday must not vanish on Thursday when its team drops to 7th, because people already predicted it. A scheduled job could pick the matches, but if the worker is down the screen is empty.

**How:**
- Store the decision: `prediction_offered_matches`, one row per match, with the reason. Rows are **added, never removed**.
- Decide lazily: listing the week and submitting a prediction both run the rules over the window's matches and insert the new rows with `ON CONFLICT DO NOTHING` (`createMany({ skipDuplicates: true })`).
- Because rows only grow, two requests racing give the same final set: the second insert is a no-op. No job, no lock.
- The submit guard reads the same table, so the screen and the server never disagree.

**In our code:** [offered-matches.service.ts](../../apps/backend/src/modules/predictions/application/offered-matches.service.ts), the pure rule [offered-matches.ts](../../apps/backend/src/modules/predictions/domain/offered-matches.ts), ADR-0039, 03 §1.6.

**Watch out:** a GET that writes is unusual. It is fine here because the write is idempotent and small; anything slow or non-idempotent belongs in a job.

**Check yourself:** why can the rule read the table "now" without making the result depend on the time of the first request?
<details><summary>Answer</summary>It can depend on it, but only for matches nobody has seen yet: once a match is offered, the row pins the decision, so everyone who sees or predicts it sees the same answer for as long as it matters.</details>
