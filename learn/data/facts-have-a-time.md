# A Fact Has a Time
> "Club X is in the Premier League" is true for some seasons, not forever. Join facts on the years they share.

**Problem:** `HIGH_PRESS` first said a player "played in Serie A" when he played for a club that is in Serie A *today* (`core.club_league`). Aboubakar played for Monza in 2010–2013, when Monza was in Serie C, and still got the card with "evidence". A wrong ✓ shown as proof is worse than a missing card.

**How:**
- Keep the time on both sides: a spell has years (`from_year`–`to_year`), a club's league has seasons (from league matches in `core.match`).
- Turn both into the same unit, the season by its end year: spell 2010–2013 → seasons 2011, 2012, 2013 (`seasons_of_spell`).
- The fact is true only if the two sets overlap (`was_club_in_league`).
- Outside the seasons we hold, write the rule down instead of guessing: after the data, the last season counts; before it, only a club in the league at both ends of our data counts (Southampton, promoted in 2012 and relegated since, does not); a league with no data gives no fact.
- Use a second source to reject a fact: in the seasons we hold a club's lineups, a player found in *other* clubs' lineups but never in this one was on loan (`is_spell_confirmed_by_lineups`).

**In our code:** [data/kb/press.py](../../data/kb/press.py) (`SeasonFacts`, `seasons_of_spell`, `was_club_in_league`), loaded by `load_press_season_facts` in [data/kb/bundle.py](../../data/kb/bundle.py).

**Watch out:** missing data must make a fact *absent* ("not in our records"), never true. Prefer a false negative to a false positive when the result is shown as proof.

**Check yourself:** A player's spell is 2015–2015. Which seasons can it be?
<details><summary>Answer</summary>Spring 2015 (season 2014-15) or autumn 2015 (season 2015-16), so it covers both 2015 and 2016.</details>
