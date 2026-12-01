# A question needs a reason to be true
> A generated question is only as good as the filter in front of it: fame, complete data and one right answer, checked before the question exists.

**Problem:** "Which club did Marlon King leave?" is a true fact nobody can play. And "who scored the first goal?" is false when an own goal or a missing goal row hides the real first goal.

**How:**
- **Fame floor first** (`config/fame.toml`): a player or club a question names must pass a Wikipedia article count; a small curated list (`famous_players.csv`) fixes what the count wrongly drops.
- **Complete or nothing**: a league champion only when every pair of clubs played; a top scorer only when the goal rows add up and the lead beats the unlinked goals; a "who scored first" only without an own goal or a tie in the minute.
- **No giveaway**: the answer's name must not appear in the steps (`make_round`), so "which team won between A and B" is not a template.
- **Rotate, do not drain**: choose per template, one per subject, with a cap per player and match, so 800 questions are not 100 about the same finals.

**In our code:** `data/kb/fame.py`, `data/kb/buzzer_core.py`, `data/kb/buzzer_finals.py`, `data/kb/buzzer.py` (`choose_rounds`), `data/tests/test_buzzer.py`.

**Watch out:** a rule that rejects too much empties a template silently. `kb bundle` prints how many rounds each template made; read it after changing a floor.

**Check yourself:** why does the league-champion template need a 4-point lead and not just "most points"?
<details><summary>Answer</summary>A points deduction we do not know of could flip a close table; a big lead cannot be flipped by one, so the answer stays true.</details>
