-- N12 RADAR (08 §22): the game type, and the radar profiles replaced with player_facts on import (07 §5.4).
ALTER TYPE "battle_game_type" ADD VALUE 'RADAR';

CREATE TABLE "player_profiles" (
    "entity_id" UUID NOT NULL,
    "eligible" BOOLEAN NOT NULL,
    "nation_entity_id" UUID,
    "continent" TEXT,
    "line" TEXT,
    "born_year" INTEGER,
    "ucl_titles" INTEGER,
    "world_cup_status" TEXT,
    "ballon_dor" INTEGER,
    "topics" TEXT[] DEFAULT ARRAY[]::TEXT[],

    CONSTRAINT "player_profiles_pkey" PRIMARY KEY ("entity_id")
);

ALTER TABLE "player_profiles" ADD CONSTRAINT "player_profiles_entity_id_fkey"
    FOREIGN KEY ("entity_id") REFERENCES "answer_entities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "player_profiles" ADD CONSTRAINT "player_profiles_nation_entity_id_fkey"
    FOREIGN KEY ("nation_entity_id") REFERENCES "answer_entities"("id") ON DELETE SET NULL ON UPDATE CASCADE;
