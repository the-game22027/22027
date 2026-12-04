-- Head-to-head and league tables for the match preview (09-match-details.md §5).
ALTER TABLE "matches" ADD COLUMN "head_to_head" JSONB, ADD COLUMN "head_to_head_fetched_at" TIMESTAMPTZ(3);

CREATE TABLE "competition_standings" (
  "competition_id" UUID NOT NULL,
  "team_id" UUID NOT NULL,
  "position" SMALLINT NOT NULL,
  "points" SMALLINT NOT NULL,
  "played_games" SMALLINT NOT NULL,
  "updated_at" TIMESTAMPTZ(3) NOT NULL,
  CONSTRAINT "competition_standings_pkey" PRIMARY KEY ("competition_id", "team_id")
);
ALTER TABLE "competition_standings" ADD CONSTRAINT "competition_standings_competition_id_fkey" FOREIGN KEY ("competition_id") REFERENCES "competitions"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "competition_standings" ADD CONSTRAINT "competition_standings_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "teams"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
