# Unknown is not zero
> A count we cannot prove is `null`, never `0`: a wrong zero looks like a fact and nobody checks it.

**Problem:** RADAR compares Champions League titles. Our lineups only start in 2013-14, so a veteran with no title *in our data* has 0 there, but may have won one in 2009. Printing 0 makes the game lie.

**How:**
- Say what the data covers: the finals we hold squads for, the seasons a spell covers.
- Cross two sources: a winners table x dated spells settles old seasons; a spell that starts or ends in the final's year is **uncertain**, not a win.
- Ask a third source only for the uncertain seasons (API-Football, 90 requests a day, cached).
- If two layers disagree, write the player to a review file and keep `null`.

**In our code:** `data/kb/radar_ucl.py` (`resolve_ucl_titles`), `data/kb/radar_profile.py`, `data/tests/test_radar_ucl.py`.

**Watch out:** `None` must travel to the end: the bundle writes `null` and the pool filter drops the player. A `0` default anywhere in between brings the lie back.

**Check yourself:** why is "no title found" after fetching API-Football still not a safe 0 when the API lists no UCL entry at all for an old player?
<details><summary>Answer</summary>The API may simply not hold old honours; absence of data is not data of absence. The 0 is accepted only when spells prove the player was never at a winning club in a covered season.</details>
