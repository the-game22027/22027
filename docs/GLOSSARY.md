# Glossary

| Term | Meaning in this project |
|---|---|
| **Authoritative** | Decided by the server/database, never by the client. Applies to locks, windows, timers, scores, battle state |
| **Kickoff lock** | The instant (`matches.kickoff_at`) after which a prediction can no longer be created or edited. Enforced with the DB clock |
| **Predictable** | Server-computed flag: match is `SCHEDULED` and `kickoff_at > now()` |
| **Pick** | One element of a prediction (`RESULT`, `EXACT_SCORE`, future `MOTM`). Stored in `prediction_picks` |
| **Revision** | A numbered snapshot of a prediction after each accepted edit (`prediction_revisions`) |
| **Result version** | `matches.result_version`; increments on each result correction so rescoring is traceable |
| **Rule set** | Versioned scoring configuration per game type (`scoring_rule_sets`). All TBD point values live here |
| **Points ledger** | Append-only `point_entries`; the single source of truth for every awarded point |
| **Supersede** | Replacing a ledger entry by marking it superseded and inserting a new one (never updating points in place) |
| **Period** | A leaderboard time window: WEEKLY, MONTHLY, SEASONAL, ALL_TIME, identified by `period_key` |
| **Projection** | Read-optimized table derived from other data and rebuildable (`leaderboard_entries`) |
| **Snapshot** | Frozen leaderboard at finalization, used as prize evidence |
| **Finalization grace** | Time after a period ends during which result corrections still change rankings (DEC-28) |
| **MOTM poll** | The voting instance for one match; window `[ended_at, ended_at + 1h)` |
| **Ended at** | Authoritative match end time from the provider; basis for the MOTM window |
| **Quiz battle / Battle** | One real-time trivia game between 2..N participants, run by one server-side engine. The only quiz mode (ADR-0010). There is no Daily Quiz and no solo mode |
| **Battle mode** | How participants were brought together: `MATCHMAKING` (random 1v1, maybe with a bot) or `ROOM` |
| **Game type** | Which game a battle plays: `BUZZER`, `CAREER`, `WHO_IS_PLAYER`, `GRID`, `IMPOSTER` and the track N games (`MINES` … `HIGH_PRESS`, `RADAR`, `EXCLUSIVE`, `WHO_HOLDS`, `SIEGE`, `FORGED`; 08 §1) (ADR-0015). Independent of the battle mode |
| **الحصار (`SIEGE`)** | 1v1 turn-based 5×5 club board game (N16, 08 §25): players start on opposite corners, move orthogonally by naming a player fitting the target cell's club and kind (`UCL_WINNER`, `BALLON_DOR`, `WORLD_CUP_WINNER`, `LEAGUE_GOALS`), and close one cell every turn until one player is trapped |
| **Closed cell** | In `SIEGE`, a board cell no player can enter again: either the cell a player moved off after a right answer (`closedBy: participantId`), or a cell burnt by a wrong answer, already-used player, or turn timeout (`closedBy: null`) |
| **مين معاه؟ (`WHO_HOLDS`)** | Rooms-only open-ended card game (N14, 08 §24, ADR-0038): players hide famous footballers behind 2 conditions, tiles flip on a live server ticker, players guess rivals' cards to earn stars, and the room host ends the match |
| **Card (كارت)** | In `WHO_HOLDS`, a player's active secret footballer on the table, with a battle-unique `cardNo`, one shown condition, and 7 tiles (the 6 radar facts plus the hidden condition) |
| **Shown condition (الشرط الظاهر)** | In `WHO_HOLDS`, the one condition out of the seat's pair that the owner chose to display face-up on their card; the other becomes the 7th face-down tile |
| **Flip (قلبة معلومة)** | In `WHO_HOLDS`, the server ticker revealing one uniformly chosen face-down tile on one uniformly chosen table card every `flipMs` |
| **Survival (صمود الكارت)** | In `WHO_HOLDS`, when a card's 7th tile opens and nobody names the player during `survivalGraceMs`: the owner scores `points.survived` (+2), the card reveals, and the owner re-picks |
| **Star (نجمة ★)** | In `WHO_HOLDS`, awarded when a player's counter reaches `starAt` (15), resetting every player's counter to 0; final room placements are decided by stars only |
| **Forge, investigate (مضروبة)** | The two phases of a `FORGED` round: each player changes one name on the real match card going to the opponent (forge), then checks the card forged for them and accuses a name or calls it clean (investigate) (08 §26.3) |
| **Lens (العدسة)** | A `FORGED` tool, once per battle: tells the investigator which part of the card was forged (goals, lineup, captain) or that it is clean, never the name (08 §26.5) |
| **Reading (الرادار)** | `RADAR`'s answer to a guess: six tiles comparing the guessed player with the hidden one, each `HIT`, `NEAR` or `MISS`, with an arrow on the number tiles (08 §22.2). The opponent sees only the colours |
| **Radar profile** | The six facts `RADAR` compares for one player (nation and continent, line, birth year, Champions League titles, World Cup status, Ballon d'Or), carried on the player facts; a player with a null field is never dealt (07 §5.4) |
| **Exclusive / clash (انفرادة / تصادم)** | In `EXCLUSIVE`, a right name that nobody else in the room wrote (it scores) / a right name that two or more players wrote (it scores nothing) (08 §23.1) |
| **Read («قريتك»)** | In `EXCLUSIVE`, a guess at a name a friend wrote, in place of the third name; a hit scores and burns the friend's exclusive (08 §23.1) |
| **Clue / reveal** | One piece of a round shown at a time by the server: a word of a question, a club of a career, a fact about a player. The client never holds clues that are not revealed yet |
| **Buzz** | A player's request to answer. The server accepts the first valid one, pauses the reveal and opens that player's answer window (DEC-54) |
| **Lockout** | After a wrong or late answer, the player cannot buzz again in that round |
| **Answer catalog** | The list of football entities a typed answer can be (players, clubs, national teams, competitions) with names and alternative names in Arabic and English. Server side only: typed text is judged against the round's accepted answers with typo tolerance (DEC-55, ADR-0021) |
| **Typo tolerance** | How many letter edits a typed answer may be away from an accepted name and still count, by name length (`answers.typoTolerance`, ADR-0021) |
| **Participant** | A seat in a battle: `HUMAN` (a user) or `BOT`. Identified in the protocol by `participantId` |
| **Matchmaking ticket** | A user's place in the Redis queue; removed when matched, cancelled, or turned into a bot battle |
| **Bot fallback** | Giving a queued player a bot opponent after `botFallbackAfterMs` (DEC-39) |
| **Topic** | What a round is about (`la-liga`, `world-cup`, `national-teams`); a round can have several. Separate from its category (what kind of question). Room hosts filter by topic (ADR-0020) |
| **First mover** | The player who moves first in a game with turns. Decided by a rock-paper-scissors duel before round 1 (`PICKING_FIRST`, ADR-0023) |
| **Lockout ladder** | Growing lock times after each wrong try (for example 3 s, 6 s, 9 s), shared by several game types (08 §9.2) |
| **Difficulty level** | A named range of difficulties a room host can pick: `EASY`, `MEDIUM`, `HARD` or `MIXED` (config `room.difficultyLevels`, DEC-64) |
| **Bot / bot profile** | Server-side participant with no socket; its accuracy and answer delays come from a configured profile (DEC-43). Never a `users` row, never earns ledger points, always labeled (DEC-40) |
| **Room (private battle room)** | A multiplayer lobby created by a host and joined with a code, holding 2 up to `room.maxPlayers` players (DEC-38); starting it creates a battle with `mode = ROOM`; can host rematches (DEC-42) |
| **Room code** | Short, unambiguous, random code identifying a live room; reusable after the room closes |
| **Host** | The room member allowed to start, remove members and close; passes to the earliest-joined member if the host leaves |
| **Activity guard** | Redis `act:{userId}`: a user is in at most one of queue, room, battle |
| **Placement** | Final rank inside a battle (1 = best; ties share). `outcome` (WIN/LOSS/DRAW) is derived from it |
| **Score vs points (battles)** | `score` = in-game number players see; `points` = what goes to the ledger, computed per battle mode from the rule set (DEC-41) |
| **Seen question** | A question a player was shown in a battle (its round started). New battles skip seen questions while the bank has unseen ones, then repeat the ones seen longest ago (DEC-44) |
| **Active socket** | The single socket allowed to send answers for a user in a battle |
| **seq** | Per-battle monotonically increasing event number used to detect gaps |
| **clientMsgId** | Client-generated UUID per command; used for duplicate detection and acks |
| **Outbox** | `outbox_events` table written in the same transaction as a state change, published to BullMQ by the worker |
| **Public entry** | A module's `index.ts`, the only thing other modules may import |
| **Provider (football)** | Source of operational match data behind `FootballDataProvider` (mock now) |
| **Provider (auth)** | Google, Facebook, X: sources of verified identities. Username + password is a fourth way in, not a provider (ADR-0031) |
| **Identity** | `(provider, provider_subject)` pointing to one internal user |
| **Session family** | Chain of rotated refresh tokens; reuse of an old one revokes the whole family |
| **Knowledge base (KB)** | `football_kb` database of verified football facts with provenance, owned by the Python pipeline |
| **Fact** | A resolved, provenance-tracked assertion in the KB with status and confidence |
| **Claim** | One source's version of an atomic fact, with its source row, snapshot and licence. Claims are never overwritten; resolution turns them into facts with a status: `VERIFIED`, `SINGLE_SOURCE` or `CONFLICT` (ADR-0022) |
| **Coverage window** | The competitions and dates a source covers. Outside its window a source is silent: missing data is not evidence (ADR-0022) |
| **Tier** | A competition's priority for questions, 1 (Champions League, top 5 leagues, World Cup, Euro, AFCON, Copa América) to 3 (other leagues), in `tiers.toml` (DEC-67) |
| **Entity xref** | `core.entity_xref`: maps every source's own id (a Transfermarkt id, a Fjelstul id, a name in martj42) to one Wikidata entity |
| **Bundle** | Versioned JSONL file of validated questions: the only interface from the KB pipeline to the app |
| **Template** | Human-written bilingual question pattern + SQL over facts + distractor strategy |
| **Distractor** | A wrong answer option, chosen from the DB and proven wrong for the question |
| **DEC-xx** | An open decision in `DECISIONS.md` |
| **A-xx / K-xx / R-xx** | Assumption / risk / requirement IDs in `architecture/00-overview.md` |
