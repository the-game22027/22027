-- P8a private rooms (03 §3.4, 02 §4.8).
-- CreateEnum
CREATE TYPE "battle_room_status" AS ENUM ('LOBBY', 'IN_BATTLE', 'CLOSED');

-- CreateTable
CREATE TABLE "battle_rooms" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "host_user_id" UUID NOT NULL,
    "status" "battle_room_status" NOT NULL DEFAULT 'LOBBY',
    "game_type" "battle_game_type" NOT NULL,
    "config" JSONB NOT NULL,
    "current_battle_id" UUID,
    "created_at" TIMESTAMPTZ(3) NOT NULL,
    "last_activity_at" TIMESTAMPTZ(3) NOT NULL,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "closed_at" TIMESTAMPTZ(3),
    "close_reason" TEXT,
    "version" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "battle_rooms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "battle_room_members" (
    "room_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "joined_at" TIMESTAMPTZ(3) NOT NULL,
    "left_at" TIMESTAMPTZ(3),
    "removed_by" UUID,

    CONSTRAINT "battle_room_members_pkey" PRIMARY KEY ("room_id","user_id")
);

-- CreateIndex
CREATE INDEX "battle_rooms_status_expires_at_idx" ON "battle_rooms"("status", "expires_at");

-- AddForeignKey
ALTER TABLE "battle_rooms" ADD CONSTRAINT "battle_rooms_host_user_id_fkey" FOREIGN KEY ("host_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "battle_room_members" ADD CONSTRAINT "battle_room_members_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "battle_rooms"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "battle_room_members" ADD CONSTRAINT "battle_room_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "battles" ADD CONSTRAINT "battles_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "battle_rooms"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- A code is unique among live rooms only, so it can be reused after a room closes.
CREATE UNIQUE INDEX "battle_rooms_live_code_key" ON "battle_rooms"("code") WHERE "status" <> 'CLOSED';
-- The rooms a host still runs, and the rooms a user is still in.
CREATE INDEX "battle_rooms_live_host_idx" ON "battle_rooms"("host_user_id") WHERE "status" <> 'CLOSED';
CREATE INDEX "battle_room_members_present_user_idx" ON "battle_room_members"("user_id") WHERE "left_at" IS NULL;
