# ADR-0037: Man of the Match is a prediction, decided by player ratings

- **Status:** Accepted
- **Date:** 2026-12-03
- **Supersedes:** the community vote of PRD 5.3 and the P9 phase (never built)
- **Related:** DEC-08 (updated), DEC-27, DEC-95, DEC-96; `09-match-details.md` §6; ADR-0036

## Context
The PRD planned a community vote for the Man of the Match, open for one hour after the final whistle (P9). It was never built. The new match details design (canvas, 2026-12-03) asks the player to pick the Man of the Match **before** kickoff, from the lineups, and shows a live "race" by player rating. The product owner chose this rule on 2026-12-03.

## Decision
- The Man of the Match is a pick of the match prediction (`MOTM` pick type), open once the lineups are stored and locked at kickoff with the same database-clock lock as the score.
- The winner is the player with the highest provider rating when the final facts arrive; ties are co-winners; without ratings there is no result.
- Points come from the prediction rule set; the values are open (DEC-95), and scoring waits for P3.2 like the score.
- The one-hour community vote and P9 are dropped.

## Consequences
+ One flow: the player predicts score and MOTM in the same place, before kickoff, like the rest of the game.
+ No poll state machine, no close jobs, no tie policy for votes.
− The winner depends on the provider's rating; a provider without ratings (football-data.org free) gives no MOTM. Development uses the mock provider for it; production needs API-Football (DEC-27).
− The result is "the provider's opinion", not the community's; the screen says "highest rating" so this is clear.
