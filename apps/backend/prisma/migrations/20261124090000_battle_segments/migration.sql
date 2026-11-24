-- 08 §19: a battle is a list of segments. A battle of several games has no single game type,
-- and each round row says which segment it belongs to.
ALTER TABLE "battle_rounds" ADD COLUMN "segment_no" SMALLINT NOT NULL DEFAULT 1;

ALTER TABLE "battles" ALTER COLUMN "game_type" DROP NOT NULL;
