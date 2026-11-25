-- N10 HIGH_PRESS (08 §20.6): the card a PRESS_STACK action added; card ids are text, so `cell` cannot hold them.
ALTER TABLE "battle_round_actions" ADD COLUMN "card_id" TEXT;
