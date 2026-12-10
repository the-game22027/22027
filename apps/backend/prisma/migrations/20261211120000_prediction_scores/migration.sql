-- CreateEnum
CREATE TYPE "score_tier" AS ENUM ('EXACT_SCORE', 'WINNER_AND_GOAL_DIFFERENCE', 'WINNER_ONLY', 'WRONG');

-- CreateTable
CREATE TABLE "prediction_scores" (
    "prediction_id" UUID NOT NULL,
    "match_result_version" INTEGER NOT NULL,
    "match_id" UUID NOT NULL,
    "rule_set_id" UUID NOT NULL,
    "tier" "score_tier" NOT NULL,
    "score_points" INTEGER NOT NULL,
    "motm_points" INTEGER,
    "points" INTEGER NOT NULL,
    "is_double" BOOLEAN NOT NULL,
    "calculated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "prediction_scores_pkey" PRIMARY KEY ("prediction_id","match_result_version")
);

-- CreateIndex
CREATE INDEX "prediction_scores_match_id_match_result_version_idx" ON "prediction_scores"("match_id", "match_result_version");

-- AddForeignKey
ALTER TABLE "prediction_scores" ADD CONSTRAINT "prediction_scores_prediction_id_fkey" FOREIGN KEY ("prediction_id") REFERENCES "predictions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "prediction_scores" ADD CONSTRAINT "prediction_scores_rule_set_id_fkey" FOREIGN KEY ("rule_set_id") REFERENCES "scoring_rule_sets"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
