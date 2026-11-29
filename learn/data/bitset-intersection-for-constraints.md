# Bitset Intersection for Stacked Constraints
> Represent each constraint card as a bitmask over eligible players so multi-card intersections run in microseconds.

**Problem:** `HIGH_PRESS` stacks up to 5 cards from ~560 options (millions of combinations), so precomputing every answer list like `GRID` is impossible, and SQL joins on every turn would be slow and complex.

**How:**
- Assign each eligible player an integer index `0..N-1` (2,102 players in dev, ~20k in prod).
- Store one bitmask per card (`bit i = 1` if player `i` satisfies that card).
- Intersecting a stack is bitwise AND (`pool = mask[c0] & mask[c1] & ...`), and checking a candidate card's tier is `(pool & mask[candidate]).bit_count()`.
- A card is dealt only when `0 < narrowed < pool.bit_count()` so every hand strictly narrows the pool and stays provable.

**In our code:** [data/kb/press.py](../../data/kb/press.py) (`deal_press_cards_python`, `measure_press_dataset`), [docs/adr/0027-player-facts-table-for-constraint-games.md](../../docs/adr/0027-player-facts-table-for-constraint-games.md).

**Watch out:**
- Always filter out burned players by ANDing `~burned_mask` before counting tiers, otherwise a card whose only match was already used looks provable.
- Python's arbitrary-precision `int` bitmasks work out of the box; in TypeScript/Node use `Uint32Array` words + popcount so bitsets stay fast past 32 bits.

**Check yourself:** Why can't we skip checking `narrowed < pool_size` when dealing cards?
<details><summary>Answer</summary>Without strict narrowing, a redundant card (like "Played in La Liga" on top of "Played for Real Madrid") would still be provable but add zero pressure to the stack.</details>
