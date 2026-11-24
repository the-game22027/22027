-- P8c topics (07 §5.9): the league each scope club plays in today, from the P118 query `kb ingest` already runs
-- to pick the clubs. A relegated club moves with the next ingest; a club outside the scope leagues has no row.
CREATE TABLE core.club_league (
  club_ref   text NOT NULL REFERENCES core.entity ON DELETE CASCADE,
  league_ref text NOT NULL,                     -- wikidata:Q9448; the league is not an entity of the catalog
  PRIMARY KEY (club_ref, league_ref)
);
