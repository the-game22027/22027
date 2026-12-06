-- CreateEnum
CREATE TYPE "offer_reason" AS ENUM ('KNOCKOUT', 'BIG_TEAM', 'MANUAL');

-- CreateTable
CREATE TABLE "prediction_offered_matches" (
    "match_id" UUID NOT NULL,
    "reason" "offer_reason" NOT NULL,
    "offered_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "prediction_offered_matches_pkey" PRIMARY KEY ("match_id")
);

-- CreateTable
CREATE TABLE "prediction_doubles" (
    "user_id" UUID NOT NULL,
    "week_starts_at" TIMESTAMPTZ(3) NOT NULL,
    "match_id" UUID NOT NULL,
    "set_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "prediction_doubles_pkey" PRIMARY KEY ("user_id","week_starts_at")
);

-- CreateIndex
CREATE INDEX "prediction_doubles_user_id_match_id_idx" ON "prediction_doubles"("user_id", "match_id");

-- AddForeignKey
ALTER TABLE "prediction_offered_matches" ADD CONSTRAINT "prediction_offered_matches_match_id_fkey" FOREIGN KEY ("match_id") REFERENCES "matches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prediction_doubles" ADD CONSTRAINT "prediction_doubles_user_id_match_id_fkey" FOREIGN KEY ("user_id", "match_id") REFERENCES "predictions"("user_id", "match_id") ON DELETE CASCADE ON UPDATE CASCADE;
