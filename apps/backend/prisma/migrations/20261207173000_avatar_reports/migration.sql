-- CreateEnum
CREATE TYPE "avatar_report_reason" AS ENUM ('INAPPROPRIATE', 'OFFENSIVE', 'IMPERSONATION', 'OTHER');

-- CreateEnum
CREATE TYPE "avatar_report_status" AS ENUM ('OPEN', 'ACTIONED', 'DISMISSED');

-- CreateTable
CREATE TABLE "avatar_reports" (
    "id" UUID NOT NULL,
    "reporter_id" UUID NOT NULL,
    "reported_user_id" UUID NOT NULL,
    "avatar_url" TEXT NOT NULL,
    "reason" "avatar_report_reason" NOT NULL,
    "note" TEXT,
    "status" "avatar_report_status" NOT NULL DEFAULT 'OPEN',
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "reviewed_at" TIMESTAMPTZ(3),

    CONSTRAINT "avatar_reports_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "avatar_reports_reported_user_id_status_idx" ON "avatar_reports"("reported_user_id", "status");

-- CreateIndex
CREATE INDEX "avatar_reports_reporter_id_reported_user_id_status_idx" ON "avatar_reports"("reporter_id", "reported_user_id", "status");

-- At most one OPEN report per reporter + target + photo URL (ADR-0041).
CREATE UNIQUE INDEX "avatar_reports_open_unique"
  ON "avatar_reports"("reporter_id", "reported_user_id", "avatar_url")
  WHERE "status" = 'OPEN';

-- AddForeignKey
ALTER TABLE "avatar_reports" ADD CONSTRAINT "avatar_reports_reporter_id_fkey" FOREIGN KEY ("reporter_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "avatar_reports" ADD CONSTRAINT "avatar_reports_reported_user_id_fkey" FOREIGN KEY ("reported_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
