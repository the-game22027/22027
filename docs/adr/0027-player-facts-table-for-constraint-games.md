# ADR-0027: A player facts table for games judged on stacked constraints

- **Status:** Accepted (2026-11-25, N10 contract step: bundle format in `07` §5.4, import checks in §5.5)
- **Date:** 2026-11-25
- **Related:** DEC-89; `08-battle-games.md` §20 (`HIGH_PRESS`); `07-football-data-and-questions.md` §5.4; ADR-0024 (the link graph)

## Context
`HIGH_PRESS` (08 §20) builds its question live during the round: players stack constraint cards, and a proof is right when the named player fits every card. With 5 cards drawn from a few hundred, the possible stacks run into the millions, so they cannot be written as rounds with stored accepted answers. That is how every other game works, apart from the link graph games. The server also has to deal cards that are guaranteed provable, and to show evidence for each ✓, both within a turn.

The link graph (ADR-0024) holds links between two entities, not a player's attributes, so it cannot answer "which players are African, played in the Bundesliga and won the Champions League".

## Decision
- **The bundle carries two new files:** `press-cards.jsonl` (the cards: id, group, parent, labels, optional entity) and `player-facts.jsonl` (per catalog player: an `eligible` flag, the cards that are true for them, with an evidence label per card). Only eligible (well-known) players create cards and feed the dealer; the others only let a less known name win a proof. Both are built offline by the pipeline from the knowledge base. Positions come from lineups, honours from finals with lineups, leagues from the seasons a club was in them (league matches, never the club's league today), and the rest from careers checked against lineups, countries and birth years. The card rules live in `data/config/press.toml`.
- **`question-bank` owns two new tables,** `press_cards` and `player_facts`, imported with the bundle. Like the catalog, an import replaces them as a whole.
- **`PlayerFactsQuery`** (the `question-bank` public entry) serves the battles module. It loads the eligible players' card sets once per process into bitsets, reloads them after an import, and answers "who fits this stack", "how many fit with this card added" and "which cards does this player fit, with evidence". The battle engine never reads the tables directly.
- **Judging stays in one place:** the catalog's `AnswerChecker` resolves the typed text to an entity; the facts then decide whether it fits. No LLM, and nothing on the request path beyond memory.

## Consequences
+ Millions of possible stacks from one table that the pipeline can rebuild and check. No hand-written questions.
+ Every right proof comes with evidence, and every dealt card is provable in our data, so the server never claims that nobody fits.
+ Other constraint games can reuse the table. A `GRID` board, for example, could be built from it instead of from precomputed cell answers.
− A fact missing from our data makes a true answer look wrong. The reveal says "not in our records" for a known player, as `BRIDGE` does (DEC-85), and honours depend on the finals we hold lineups for.
− Bundle size and memory grow with the facts: about 20,000 players × 10–20 cards each. That is small, but it is another full-replace import.
