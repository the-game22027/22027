# Accept an upload safely
> Never store or serve the bytes a client sent: decode them, rebuild the picture, and pick the name yourself.

**Problem:** an "image" can be an SVG with a script, a 30 000 × 30 000 pixel bomb, or a JPEG carrying the player's GPS position in EXIF.
**How:**
- Cap the size while reading (multer `limits.fileSize` → `413`), not after.
- Decode with `sharp` under `limitInputPixels`; allow raster formats only.
- Re-encode (256 × 256 WebP): metadata is dropped, the output is ours.
- The server names the key (`avatars/<user>/<uuid>.webp`); a new name per upload lets the file be cached forever.
- Storage behind a port: a disk in development, S3/R2 in production, and production refuses the disk.

**In our code:** [sharp-avatar-processor.ts](../../apps/backend/src/modules/users/infrastructure/sharp-avatar-processor.ts), [users.facade.ts](../../apps/backend/src/modules/users/application/users.facade.ts), [object-storage.ts](../../apps/backend/src/shared/infrastructure/storage/object-storage.ts), [auth.module.ts](../../apps/backend/src/modules/auth/auth.module.ts).
**Watch out:** players showing pictures to strangers also need report and block (store rules).
**Check yourself:** why is checking `Content-Type: image/png` worthless?

<details><summary>Answer</summary>The client writes that header; only decoding the bytes tells what the file is.</details>
