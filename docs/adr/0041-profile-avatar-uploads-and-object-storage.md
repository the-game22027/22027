# ADR-0041: Profile photo uploads, object storage port, and avatar reporting

- **Status:** Accepted
- **Date:** 2026-12-07
- **Related:** ADR-0002 (clean architecture), ADR-0040 (mobile image cache and `PATCH /v1/me` safety), API §6.2

## Context
ADR-0040 closed arbitrary `avatarUrl` strings on `PATCH /v1/me` and added disk caching on mobile, leaving players with only their sign-in provider photo or initials. On 2026-12-07 the product owner decided that v1.0 must let players upload and remove their own profile photos directly from the app.

User-uploaded photos introduce three concrete requirements:
1. **No paid or discontinued local infrastructure:** MinIO was archived and removed from Docker Hub in 2026, so dev must not depend on it.
2. **Image safety:** clients must never dictate file paths, content types, raw bytes, or EXIF metadata (such as GPS coordinates) served to other users.
3. **Store UGC compliance:** letting players display uploaded photos to strangers (leaderboards, random battles, search) requires an in-app report path alongside blocking.

## Decision
- **Object storage port (`@shared/infrastructure/storage`):**
  - `ObjectStorage` port (`put`, `delete`, `keyFromPublicUrl`).
  - **Local dev adapter (`STORAGE_DRIVER=local`):** writes validated keys under `STORAGE_LOCAL_DIR` (`var/media` by default) and serves `/media/*` from the API process with `Cache-Control: public, max-age=31536000, immutable` and `X-Content-Type-Options: nosniff`. Zero extra containers in dev.
  - **Production adapter (`STORAGE_DRIVER=s3`):** `@aws-sdk/client-s3` against Cloudflare R2 or any S3-compatible bucket behind `STORAGE_PUBLIC_BASE_URL` (`https`).
  - **Tests:** the local adapter on a temporary directory.
  - **Production refuses `local`** (`NODE_ENV=production` needs `STORAGE_DRIVER=s3`): a local disk is lost on every deploy and its URLs point at localhost.
- **Upload & delete endpoints:**
  - `PATCH /v1/me` remains `avatarUrl: null` only (ADR-0040).
  - `PUT /v1/me/avatar` accepts one `multipart/form-data` `file` (`AVATAR_MAX_UPLOAD_BYTES`, 5 MB by default, refused with `413` while it is read; rate-limited per user). The backend decodes with `sharp` (pixel-bomb limited, strict raster format allow-list — SVG rejected), auto-orients, center-crops to `256×256`, re-encodes to WebP (stripping all EXIF/IPTC/XMP metadata), stores under an immutable key `avatars/{userId}/{uuid}.webp`, updates `user_profiles.avatar_url`, and best-effort deletes the previous managed object.
  - `DELETE /v1/me/avatar` (and `PATCH /v1/me { avatarUrl: null }`) clears `avatar_url` and deletes any previous managed object.
- **Avatar reporting (UGC safety):**
  - `POST /v1/users/{userId}/avatar-report` records an `AvatarReport` (`INAPPROPRIATE | OFFENSIVE | IMPERSONATION | OTHER` + optional note) against the target user's current `avatar_url`. Self-reports, blocked users, and users without a photo are rejected; duplicate open reports by the same reporter for the same `avatar_url` are idempotent.
- **Mobile loopback exception in debug builds only:**
  - `MediaCache.safeHttpsUrl` stays strictly `https` in release builds, and accepts loopback `http://localhost` / `127.0.0.1` / `10.0.2.2` only when `kDebugMode` is true so `STORAGE_DRIVER=local` works over `adb reverse`.

## Consequences
+ Players can pick a photo from gallery or camera, crop/normalize automatically server-side, or remove it cleanly.
+ Zero third-party cost or discontinued containers in local development; one env-var switch moves to Cloudflare R2 / S3 in production.
+ Immutable UUID object keys pair cleanly with 1-year CDN/mobile caching and instant updates on replacement.
− Moderation review of `avatar_reports` is still manual/DB-level until the admin dashboard ships.
− Replacing or removing a photo deletes its object, so a reviewer may no longer see a reported photo; keep reported objects when the review tool is built.
− Account deletion does not delete the uploaded photo yet: there is no deletion worker (the account only becomes `PENDING_DELETION`).
