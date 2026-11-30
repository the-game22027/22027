# Question bundles

Each folder is one bundle: `manifest.json`, `questions.jsonl` and optionally `catalog.jsonl`, `links.jsonl` and `link-matches.jsonl` (the `ONE_TWO` link graph). The format is the contract between the Python pipeline and the app (`docs/architecture/07-football-data-and-questions.md` §5.4-5.5).

Import one into the app database (from `apps/backend`):

```bash
npm run cli -- questions:import ../../data/bundles/dev-0015
npm run cli -- questions:publish dev-0015 --include-drafts   # development only: the rounds are unreviewed
```

Importing the same bundle twice changes nothing. A bundle version is never reused: a changed bundle gets a new folder and a new `bundleVersion`.

## dev-0017 (N12 `RADAR` and N13 `EXCLUSIVE` data slice)

dev-0016 plus **`profile` on every `player-facts.jsonl` line** (6,506 players; the six RADAR facts plus the player's `topics`, any fact null when we cannot trust it; **1,743** eligible players have all six), **10 `RADAR` pool lines** (the whole pool, and each topic with 60+ eligible players whose profile lists it) and **60 `EXCLUSIVE` lots** of 3 lists (8 to 30 catalog players each, different kinds and sizes; scorers, assisters, World Cup squads, winning final squads, Ballon d'Or windows). Every dev-0016 round is unchanged. Champions League titles come from lineups (2014-2025) and the winners table `kb_overrides/ucl_winners.csv` crossed with dated spells; a season the spells cannot settle stays null (274 eligible players, no outside source for now). Historical nations are mapped by `kb_overrides/historical_nations.csv`. `COMPETITION_COACHES` lists are not built: coaches are not catalog entries (08 §23.4). **The backend must learn `RADAR`, `EXCLUSIVE` and `profile` before this bundle imports** (08 §22.5, §23.5).

```bash
.venv/bin/python -m kb bundle --version dev-0017 --out bundles/dev-0017 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --threads 100 --imposters 40 --press-rounds 80 --radar-min-pool 60 --exclusives 60 --exclusive-min-answers 8 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0016 (N10 `HIGH_PRESS` data slice)

dev-0015 plus **80 `HIGH_PRESS` base-card rounds**, **`press-cards.jsonl`** (300 constraint cards: `ORIGIN` 71, `POSITION` 4, `ERA` 3, `CLUB` 206, `LEAGUE` 8, `HONOUR` 8) and **`player-facts.jsonl`** (6,462 catalog players: the 2,102 at sitelinks ≥ 40 are `eligible` and decide the cards and the dealer, the rest only let a less known name win a proof; 08 §20.5, ADR-0027). League cards come from the seasons a club was in the league, and the card rules (eras, honours, minimums) from `config/press.toml`. Import it with `npm run cli -- questions:import ../../data/bundles/dev-0016` (backend N10, 2026-11-25); then `questions:publish dev-0016 --include-drafts` in development.

```bash
.venv/bin/python -m kb bundle --version dev-0016 --out bundles/dev-0016 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --threads 100 --imposters 40 --press-rounds 80 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0015 (current backend bundle)

dev-0014 with **topic tags** (07 §5.9, P8c): every line has `topics`, and the manifest lists the 14 topics at least one line uses (`copa-america` has none). Same 689 rounds, catalog and link graph: importing over dev-0014 leaves every round unchanged and only retags them. 529 rounds have a topic; 160 have none and play only under General: every `BRIDGE` and 29 of 30 `HEX` (no league holds half the board's clubs), 68 `THREAD` (finals of competitions outside `topics.toml`), 12 `VAULT`, 11 `MINES`. Rounds per topic: premier-league 240, serie-a 212, ligue-1 167, national-teams 169, la-liga 163, bundesliga 159, primeira-liga 74, champions-league 67, saudi-pro-league 64, eredivisie 46, euro 40, world-cup 18, afcon 14, egyptian-premier-league 6.

```bash
.venv/bin/python -m kb bundle --version dev-0015 --out bundles/dev-0015 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --threads 100 --imposters 40 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0014

dev-0013 plus **40 `IMPOSTER` secrets** (08 §18.5): the best-known catalog players with a club in the catalog, 20 at difficulty 1 and 20 at difficulty 2 (only those exist above 60 sitelinks). 689 rounds; the 8,192-entity catalog and the 22,876-link graph are identical to dev-0013 (every secret was already in the catalog). Importing over dev-0013 adds the 40 rounds and leaves the other 649 unchanged.

```bash
.venv/bin/python -m kb bundle --version dev-0014 --out bundles/dev-0014 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --threads 100 --imposters 40 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0013

dev-0012 plus **100 `THREAD` chains** (08 §17.4): five rooms from a final, one answer per room, at most 3 threads per final, spread over difficulties 1–5 (23, 22, 22, 22, 11). 649 rounds; the catalog grows to 8,192 entities (thread answers below the development cut are kept), the 22,876-link graph is the same.

```bash
.venv/bin/python -m kb bundle --version dev-0013 --out bundles/dev-0013 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --threads 100 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0012

dev-0011 plus **40 `BRIDGE` boards** (08 §16.4): 4 × 4 boards of the 60 most popular catalog clubs, every neighbouring pair with at least 3 common scorers in the bundle's own link graph. 549 rounds; the catalog and the 22,876-link graph are the same as dev-0011. Because this graph links only players with 60+ sitelinks, the boards come out hard (difficulty 3–5: 6, 15, 19); boards from the full graph spread over 1–5.

```bash
.venv/bin/python -m kb bundle --version dev-0012 --out bundles/dev-0012 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --bridges 40 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0011

Every game type so far: 60 `CAREER`, 60 `BUZZER`, 60 `WHO_IS_PLAYER`, 19 `GRID`, 40 `MINES`, 60 `AUCTION`, 60 `VAULT`, 30 `HEX`, 60 `LINEUP` and 60 `ONE_TWO` seeds (509 rounds), a catalog of 8,187 entities, and a link graph of 22,876 links between players with 60+ sitelinks and clubs (08 §15.4). Importing it replaces the app's whole link graph. dev-0008 to dev-0010 are the same without the later game types.

```bash
.venv/bin/python -m kb bundle --version dev-0011 --out bundles/dev-0011 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --vaults 60 --hexes 30 --lineups 60 --one-twos 60 --links-min-player-sitelinks 60 --catalog-min-player-sitelinks 40
```

## dev-0007

Like dev-0006, plus **60 `AUCTION` rounds**: each a lot of 3 lists (a club's scorers or assist providers in one competition season, 6-30 names, every name in the catalog; 08 §11.4), built from the goals of `core.goal`. 299 rounds, catalog of 7,946 entities.

```bash
.venv/bin/python -m kb bundle --version dev-0007 --out bundles/dev-0007 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --auctions 60 --catalog-min-player-sitelinks 40
```

## dev-0006

Built from the knowledge base rebuilt on 2026-11-19 (`mul` names, cities out of careers): 60 `CAREER`, 60 `BUZZER`, 60 `WHO_IS_PLAYER`, 19 `GRID` and **40 `MINES`** categories (a club plus a citizenship or a decade, 20-40 players each, from the 100 most popular clubs; 08 §10.4). 239 rounds, catalog of 7,791 entities.

```bash
.venv/bin/python -m kb bundle --version dev-0006 --out bundles/dev-0006 --careers 60 --buzzers 60 --who 60 --grids 30 --mines 40 --catalog-min-player-sitelinks 40
```

## dev-0005

The same 199 rounds as dev-0004; its catalog lines carry `nameWords` (ADR-0021), so a distinctive first or last name alone is accepted when typed (`ليونيل` for Messi). Importing it over dev-0004 keeps every round and moves them to dev-0005.

## dev-0004

Like dev-0003, plus 19 `GRID` boards (3 clubs × 3 nationalities, 07 §5.8), spread over difficulties 1-4: 199 rounds, catalog of 7,247 entities (grid cells list every valid player, so many more players are referenced).

## dev-0003

Like dev-0002, plus 60 `WHO_IS_PLAYER` rounds (07 §5.8): 180 rounds, catalog of 3,838 entities. Importing it over dev-0002 keeps the 120 shared rounds and moves them to dev-0003, so publishing dev-0003 covers all 180.

## dev-0002

Generated from `football_kb` (07 §5.8): 60 `CAREER` and 60 `BUZZER` rounds (first club, joined in year, nationality), spread over difficulties 1-5, with a development catalog of 3,831 players, clubs and countries (popular players and everything they point at). Rebuild it from `data/` after a new ingest, with a new version:

```bash
.venv/bin/python -m kb bundle --version dev-0006 --out bundles/dev-0006 --careers 60 --buzzers 60 --who 60 --grids 30 --catalog-min-player-sitelinks 40
```

The same knowledge base and arguments give the same bytes. Every round is `DRAFT`: no person has reviewed them yet, so publish them with `--include-drafts`, which production refuses.

## dev-0001 (legacy)

50 hand-written multiple-choice questions (World Cup, Euros, Champions League, Ballon d'Or). Battles no longer play multiple choice (ADR-0015), so nothing picks them; they stay as a fixture for the importer. Every question is `DRAFT`.
