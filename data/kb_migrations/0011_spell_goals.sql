-- N15 SIEGE (07 §5.10): per-spell league goals (P1351) and appearances (P1350) from Wikidata P54 qualifiers.
-- NULL means unknown, never 0.
ALTER TABLE core.career_spell
  ADD COLUMN IF NOT EXISTS league_goals int NULL CHECK (league_goals IS NULL OR league_goals >= 0),
  ADD COLUMN IF NOT EXISTS league_apps  int NULL CHECK (league_apps IS NULL OR league_apps >= 0);
