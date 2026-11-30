# Unknown is not zero
> A count we cannot prove is `null`, never `0`: a wrong zero looks like a fact and nobody checks it.

**Problem:** RADAR compares Champions League titles. Our lineups only start in 2013-14, so a veteran with no title *in our data* has 0 there, but may have won one in 2009. Printing 0 makes the game lie.

**How:**
- Say what the data covers: the finals we hold squads for, the seasons a spell covers.
- Cross two sources: a winners table x dated spells settles old seasons; a spell that starts or ends in the final's year is **uncertain**, not a win.
- An uncertain season stays `null` until a better source settles it (a third source is on hold, ADR-0034).

**In our code:** `data/kb/radar_ucl.py` (`resolve_ucl_titles`), `data/kb/radar_profile.py`, `data/tests/test_radar_ucl.py`.

**Watch out:** `None` must travel to the end: the bundle writes `null` and the pool filter drops the player. A `0` default anywhere in between brings the lie back.

**Check yourself:** a veteran has no title in our lineups (they start in 2013-14). Why is his count `null` and not `0`?
<details><summary>Answer</summary>Absence of data is not data of absence: he may have won one in 2009. The 0 is accepted only when his dated spells prove he was never at a winning club in a covered season.</details>
