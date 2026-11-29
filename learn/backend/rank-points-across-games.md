# Rank points across different games
> Turn each game's raw score into a place, then add up places: never add raw scores of different games.

**Problem:** a battle of several games (08 §19) with summed raw points is decided by whichever game hands out the biggest numbers. A GRID line or an AUCTION list is worth many points; a BUZZER answer is worth a few. Win two segments by one point, lose the GRID by 40, and you "lose" the match.

**How:**
- Each segment ranks its players by their own raw points; ties share the higher place (1, 1, 3).
- Each player gets `pointsPerPlayerBeaten` for every player below them: 1v1 is 1 or 0, so three segments are best of three; a room of 4 gives 3, 2, 1, 0.
- The battle ranks by total place points; ties by segments won alone, then by the last segment's raw points.
- A one-game battle keeps its raw score, so nothing changes for it.

**In our code:** [`scoreSegment`, `placeParticipantsBySegments`](../../apps/backend/src/modules/battles/domain/segments.ts), used by `LiveBattle.endSegment` and `completeBattle` in [live-battle.ts](../../apps/backend/src/modules/battles/application/live-battle.ts).

**Watch out:** a segment ended early by `targetScore` still ranks on its own points, not the battle's; show players their place points, or the scoreboard and the result will disagree.

**Check yourself:** why not normalize raw points to 0-1 per game instead?
<details><summary>Answer</summary>Normalizing needs each game's maximum score, which changes with content (a 9-cell grid vs a 25-cell hex) and config. Places only need an order, so every game counts the same without knowing its scale.</details>
