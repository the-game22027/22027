# Facet counts with `unnest` + `GROUP BY`
> "How many rounds per topic and level?" is one query: unnest each row's tags, then group by tag.

**Problem:** a room host picks topics, but a topic with 3 La Liga careers cannot fill a 5-round game. The app needs every topic's count, at every difficulty, before the host chooses. One `count(*)` per topic per level is 15 topics × 4 levels = 60 queries.

**How:**
- `CROSS JOIN LATERAL unnest(q.topics) AS tag(slug)` turns one row with `{la-liga, world-cup}` into two rows, one per tag.
- `GROUP BY tag.slug, q.difficulty` then counts each (topic, difficulty) pair in one pass. A round with two topics counts in both, which is what "rounds this topic can play" means.
- Use the same `WHERE` as the real selection (`buildPlayableContentCondition`), so the count never promises a round the battle would skip.
- Map difficulties to levels in the application (`countRoundsPerRoomLevel`): levels are config and can change without touching SQL.

**In our code:** `countPlayableContentPerTopicAndDifficulty` in [prisma-question-read.repository.ts](../../apps/backend/src/modules/question-bank/infrastructure/prisma-question-read.repository.ts), [room-topics.query.ts](../../apps/backend/src/modules/battles/application/room-topics.query.ts).

**Watch out:**
- Untagged rows vanish in the `unnest` (no element, no row). That is right for topic counts; General is counted elsewhere.
- Facet counts ignore what *this* player has seen. A start can still fail with `NOT_ENOUGH_CONTENT`.

**Check yourself:** why not sum the per-topic counts to get the General count?
<details><summary>Answer</summary>A round tagged with two topics is counted twice, and untagged rounds are not counted at all.</details>
