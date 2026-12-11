-- H1 hardening indexes. Each one serves a query that exists today.

-- Team form (`listTeamResults`): finished matches of one team before a date, newest first, on either side.
CREATE INDEX "matches_home_team_id_kickoff_at_idx" ON "matches"("home_team_id", "kickoff_at");
CREATE INDEX "matches_away_team_id_kickoff_at_idx" ON "matches"("away_team_id", "kickoff_at");

-- Outbox claim and backlog gauge only read unpublished rows. The old index also held every published row,
-- which are never purged, so it grew with the whole history. A partial index stays as small as the backlog.
-- Raw SQL: Prisma cannot declare a partial index (like the partial indexes of battle_participants).
DROP INDEX "outbox_events_published_at_dead_lettered_at_available_at_id_idx";
CREATE INDEX "outbox_events_unpublished_idx" ON "outbox_events" ("available_at", "id") WHERE "published_at" IS NULL;
