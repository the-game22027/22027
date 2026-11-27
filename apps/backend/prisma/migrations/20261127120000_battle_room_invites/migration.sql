-- P8e (03 §3.6): in-app room invites. Expiry is read from expires_at, so no timer runs.
CREATE TABLE "battle_room_invites" (
    "id" UUID NOT NULL,
    "room_id" UUID NOT NULL,
    "inviter_id" UUID NOT NULL,
    "invitee_id" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "answered_at" TIMESTAMPTZ(3),
    CONSTRAINT "battle_room_invites_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "battle_room_invites" ADD CONSTRAINT "battle_room_invites_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "battle_rooms"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "battle_room_invites" ADD CONSTRAINT "battle_room_invites_inviter_id_fkey" FOREIGN KEY ("inviter_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "battle_room_invites" ADD CONSTRAINT "battle_room_invites_invitee_id_fkey" FOREIGN KEY ("invitee_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- One live invite per friend per room (Prisma cannot express a partial index).
CREATE UNIQUE INDEX "battle_room_invites_one_pending_per_invitee" ON "battle_room_invites" ("room_id", "invitee_id") WHERE "status" = 'PENDING';
-- The invitee's list of waiting invites.
CREATE INDEX "battle_room_invites_pending_by_invitee" ON "battle_room_invites" ("invitee_id", "expires_at") WHERE "status" = 'PENDING';
