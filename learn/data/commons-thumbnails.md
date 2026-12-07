# A free logo from Wikimedia Commons
> Wikidata says which file is a club's logo; Commons serves a small PNG of it at a URL you can compute.

**Problem:** FAKE XI shows both teams' crests, with no paid source and no licence trouble.

**How:**
- Wikidata `P154` is a club's logo; a national team has none, so we use its country's flag (`P41` of `P1532`/`P17`).
- Commons keeps a file under `/thumb/<a>/<ab>/<name>/<width>px-<name>`, `<a>`/`<ab>` being the first hex digits of the MD5 of the name (spaces → `_`). An SVG's thumbnail ends in `.png`. Computing it saves a redirect per image.
- **Only standard widths work** (120, 250, …): `128px` is a 400. We measured it before trusting it.
- Big clubs (Real Madrid, Barça, Arsenal…) have no free logo, so they are not on Commons: a hand-kept `kb_overrides/team_logos.csv` (with each row's source) fills them, and the app falls back to the short code.
- The new fields are **optional** in the contract: an older bundle still plays and the app falls back to the title.

**In our code:** [team_logos.py](../../data/kb/team_logos.py), [lineup_rounds.py](../../data/kb/lineup_rounds.py), [lineup-round-runner.ts](../../apps/backend/src/modules/battles/application/rounds/lineup-round-runner.ts), [lineup_teams.dart](../../apps/mobile/lib/features/battles/games/lineup/domain/models/lineup_teams.dart).

**Check yourself:** why measure the coverage (18 of 31) before building anything?
<details><summary>Answer</summary>It decided the design: at 35% for clubs alone, the fallback and the override file were needed from day one, and the owner had to choose the source knowing it.</details>
