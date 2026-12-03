-- Match facts for the match details screen (09-match-details.md §5).
ALTER TABLE "matches" ADD COLUMN "venue" TEXT, ADD COLUMN "live_minute" SMALLINT, ADD COLUMN "facts_final_at" TIMESTAMPTZ(3);

ALTER TABLE "match_squad_players"
  ADD COLUMN "position" TEXT,
  ADD COLUMN "grid_row" SMALLINT,
  ADD COLUMN "grid_column" SMALLINT,
  ADD COLUMN "rating" DECIMAL(3,1);

CREATE TABLE "match_lineups" (
  "match_id" UUID NOT NULL,
  "team_id" UUID NOT NULL,
  "formation" TEXT,
  CONSTRAINT "match_lineups_pkey" PRIMARY KEY ("match_id", "team_id")
);

CREATE TABLE "match_events" (
  "id" UUID NOT NULL,
  "match_id" UUID NOT NULL,
  "team_id" UUID NOT NULL,
  "sort_order" SMALLINT NOT NULL,
  "minute" SMALLINT NOT NULL,
  "extra_minute" SMALLINT,
  "type" TEXT NOT NULL,
  "player_name" TEXT NOT NULL,
  "related_player_name" TEXT,
  CONSTRAINT "match_events_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "match_events_match_id_sort_order_idx" ON "match_events"("match_id", "sort_order");

CREATE TABLE "match_team_stats" (
  "match_id" UUID NOT NULL,
  "team_id" UUID NOT NULL,
  "key" TEXT NOT NULL,
  "value" DECIMAL(6,1) NOT NULL,
  CONSTRAINT "match_team_stats_pkey" PRIMARY KEY ("match_id", "team_id", "key")
);

ALTER TABLE "match_lineups" ADD CONSTRAINT "match_lineups_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "match_lineups" ADD CONSTRAINT "match_lineups_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "teams"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "match_events" ADD CONSTRAINT "match_events_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "match_events" ADD CONSTRAINT "match_events_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "teams"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "match_team_stats" ADD CONSTRAINT "match_team_stats_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "match_team_stats" ADD CONSTRAINT "match_team_stats_team_id_fkey" FOREIGN KEY ("team_id") REFERENCES "teams"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
