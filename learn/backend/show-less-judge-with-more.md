# Show less, judge with more
> The card a player sees can be a subset; the server keeps the full truth to judge answers.

**Problem:** showing all 22 starters made Bluff a memory test, but hiding them must not turn a real starter into a "lie".
**How:**
- The card shows 4 starters per side (one per line); the other real starters go to `otherStarters`, which never leaves the server.
- A goal lie may name any player of the match, shown or not; a starter lie must come from the bench, so a real starter can never be a lie.
- The bundle validator checks the shape (4 starters, GK/DEF/MID/FWD in order) before anything is imported.

**In our code:** [forged_cards.py](../../data/kb/forged_cards.py), [forged-card.ts](../../apps/backend/src/modules/battles/domain/games/forged-card.ts), [question-rules.ts](../../apps/backend/src/modules/question-bank/domain/question-rules.ts).
**Watch out:** changing a content shape makes older bundles fail validation; say so where the import command is documented.
**Check yourself:** why can't a starter lie come from `otherStarters`?

<details><summary>Answer</summary>They really started the match: swapping one in would put a true name on the card while the game calls it a lie.</details>
