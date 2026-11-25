-- N10 HIGH_PRESS (08 §20, ADR-0027): constraint cards and the facts of each player, replaced as a whole on import.
ALTER TYPE "battle_game_type" ADD VALUE 'HIGH_PRESS';

ALTER TABLE "question_import_batches" ADD COLUMN "press_facts_checksum" TEXT;

CREATE TYPE "press_card_group" AS ENUM ('ORIGIN', 'POSITION', 'ERA', 'CLUB', 'LEAGUE', 'HONOUR');

CREATE TABLE "press_cards" (
    "card_id" TEXT NOT NULL,
    "group" "press_card_group" NOT NULL,
    "parent_card_id" TEXT,
    "labels" JSONB NOT NULL,
    "entity_ref" TEXT,

    CONSTRAINT "press_cards_pkey" PRIMARY KEY ("card_id")
);

CREATE TABLE "player_facts" (
    "entity_id" UUID NOT NULL,
    "card_id" TEXT NOT NULL,
    "eligible" BOOLEAN NOT NULL,
    "evidence" JSONB NOT NULL,

    CONSTRAINT "player_facts_pkey" PRIMARY KEY ("entity_id", "card_id")
);

ALTER TABLE "player_facts" ADD CONSTRAINT "player_facts_entity_id_fkey"
    FOREIGN KEY ("entity_id") REFERENCES "answer_entities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "player_facts" ADD CONSTRAINT "player_facts_card_id_fkey"
    FOREIGN KEY ("card_id") REFERENCES "press_cards"("card_id") ON DELETE CASCADE ON UPDATE CASCADE;
