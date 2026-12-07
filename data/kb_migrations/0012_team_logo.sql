-- 07 §5.11 (DEC-106): one logo per team, from Wikidata: a club's logo (P154) or a national team's
-- country flag (P41). The bundle turns the Commons file into a thumbnail URL; kb_overrides wins over it.
CREATE TABLE core.team_logo (
  team_ref    text PRIMARY KEY,            -- wikidata:Q8682
  commons_file text NOT NULL,              -- "Real Madrid CF.svg", as on Commons (spaces, no prefix)
  via         text NOT NULL CHECK (via IN ('P154', 'FLAG')),
  fetched_at  timestamptz NOT NULL DEFAULT now()
);
