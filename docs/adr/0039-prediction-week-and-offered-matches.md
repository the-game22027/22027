# ADR-0039: A prediction week of offered matches, with one weekly double

- **Status:** Accepted
- **Date:** 2026-12-06
- **Related:** DEC-01, DEC-15, DEC-95, DEC-102, DEC-103, DEC-104; `03-workflows.md` §1.6

## Context
Until now any stored match could be predicted, so a player could farm points on Toulouse against Monaco, and a player with more time would predict more matches and win the leaderboard on volume. The product owner wants a short list of big matches, the same for every player, shown in a fixed Saturday-to-Friday week, and scoring without match weights or underdog bonuses because they read like betting.

## Decision
- The server offers matches by rules in a config file: every Champions League knockout match, and league-phase or domestic league matches when a big team plays. Big teams are a fixed list plus the top N of a league table where N is set.
- The player sees the current week up to today, today and tomorrow, nothing later. The week is the leaderboard week (Saturday, `Africa/Cairo`), computed by the leaderboards period calendar.
- An offered match is stored and never withdrawn. Offering runs lazily inside the listing and submit requests, with `ON CONFLICT DO NOTHING`.
- One prediction per week counts double, movable until the doubled match kicks off.
- Points: exact score 10, winner and goal difference 4, winner 2, else 0; MOTM +5. All values are in the `PREDICTION` rule set.

## Alternatives
- **A scheduled job that picks the matches:** clearer timing, but the matches screen would be empty whenever the worker is down, and dev would need the worker running. Lazy offering gives the same result for every reader because the rows only grow.
- **Editorial picks by hand:** best control, but a daily chore for one person; can be added later as a pin/hide command on the same table.
- **Every match of the covered leagues:** simplest, but volume beats skill on the leaderboard.

## Consequences
+ Every player predicts the same matches, so the leaderboard measures skill, not time spent.
+ The rules are data: adding a team or a league is a config change.
− A team identity needs a provider ref per team in the config (`Team` has no stable code).
− Listing the week can write rows. It is idempotent and small, but a read endpoint now has a write path.
− The Egyptian league is not ingested yet; its rules wait in the config until the API-Football competition is added.
