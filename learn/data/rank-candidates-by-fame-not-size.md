# Rank candidates by fame, not by size
> "The clubs with the most players" and "the clubs people know" are different lists. Rank by the sum of the players' popularity, not by how many players there are.

**Problem:** Grid picked its 20 candidate clubs by how many players each had in the knowledge base. Old clubs with long squad histories (Genoa, Espanyol, Leeds) came before Chelsea, PSG and Bayern, and boards felt random.

**How:**
- Fame of a club = the sum of its players' Wikipedia sitelinks. Same for countries.
- Take the 30 most famous clubs, then try every combination; a board is kept only if every cell has enough answers.
- Each kind of column (club, World Cup, Ballon d'Or) gets its own share, so the honour with the most winners never takes every slot.
- To tune the generator, a scratch script loads the facts once, caches them, and reruns only `grid_rounds` (20 seconds instead of an 8-minute bundle).

**In our code:** `most_famous` in [grids.py](../../data/kb/grids.py), the honours in [grid_honours.py](../../data/kb/grid_honours.py), tests in [test_grids.py](../../data/tests/test_grids.py).

**Watch out:** a sum still leans towards long lists a little. Check the picked list by eye after every change.

**Check yourself:** why did the World Cup take all 9 honour boards before each honour got its own share?
<details><summary>Answer</summary>The picker took boards in difficulty order from one pooled list. World Cup cells have many more answers, so its boards were easy and came first; the Ballon d'Or boards, harder, never got a slot.</details>
