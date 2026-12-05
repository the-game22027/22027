# Wikidata qualifiers on career statements
> Qualifiers (`pq:`) attach facts like league goals and appearances to one specific club spell, but missing or vandalised values must be filtered before trusting sums.

**Problem:** `SIEGE` needs "scored 100+ league goals for {club}" across decades of football history. Wikidata stores those counts as qualifiers `pq:P1351` (goals) and `pq:P1350` (appearances) on `p:P54` (member of sports team) statements, but some spells have goals with no appearances (e.g., an appearances count typed in the goals field, like Joshua Kimmich at Bayern) or goalkeepers whose goals-conceded were entered as goals scored (e.g., Christian Abbiati at Milan).

**How:**
- Fetch `OPTIONAL { ?statement pq:P1351 ?goals }` and `OPTIONAL { ?statement pq:P1350 ?apps }` inside the existing `p:P54` spell query — zero extra SPARQL round trips.
- Parse quantity strings into non-negative integers and store them nullable on `core.career_spell`.
- Reject a club total if any spell has goals without appearances, if any spell has `goals > 1.5 × apps` (`2 * goals > 3 * apps`), or if the player is a goalkeeper (`pos:GK`).
- Sum across repeated spells at the same club (Cristiano Ronaldo at Man Utd: 84 + 19 = 103), and let a reviewed CSV override replace any Wikidata sum.

**In our code:** `OPTIONAL` qualifiers and `integer_of_wikidata_quantity` in [ingest.py](../../data/kb/ingest.py); pure filters and CSV overrides in [club_goals.py](../../data/kb/club_goals.py); review dump `.out/siege-league-goals-review.csv` from [sieges.py](../../data/kb/sieges.py).

**Watch out:**
- One player can have two separate `P54` spells at the same club; check each spell's rate before summing, or a good spell hides a corrupt one.
- Never silently coerce a missing qualifier to `0` — `NULL` means "unknown", while `0` means "zero goals".

**Check yourself:** why reject a player's club total when `league_goals` is set (`318`) but `league_apps` is `NULL`?
<details><summary>Answer</summary>Without appearances you cannot check the goal rate, and on Wikidata an unaccompanied number in P1351 is frequently the player's appearances count typed into the wrong property.</details>
