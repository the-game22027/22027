-- CreateTable
CREATE TABLE "password_known_devices" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "token_hash" BYTEA NOT NULL,
    "failed_attempts" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(3) NOT NULL,
    "last_used_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "password_known_devices_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "password_known_devices_token_hash_key" ON "password_known_devices"("token_hash");

-- CreateIndex
CREATE INDEX "password_known_devices_user_id_idx" ON "password_known_devices"("user_id");

-- AddForeignKey
ALTER TABLE "password_known_devices" ADD CONSTRAINT "password_known_devices_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
