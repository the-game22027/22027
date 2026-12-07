# Image disk cache
> Keep a downloaded picture on the phone so the next start does not fetch it again.

**Problem:** `Image.network` caches in memory only; every app start downloads every crest again.
**How:**
- `cached_network_image` + one `CacheManager` per kind of picture.
- `stalePeriod` deletes files nobody used for that long. It is **not** how long a file stays fresh: that is the server's `Cache-Control`.
- Decode small with `memCacheWidth` only. Setting the height too stretches a picture that is not square.
- Personal pictures are deleted when the session ends, however it ends (listen to the session, not to the logout button).

**In our code:** [media_cache.dart](../../apps/mobile/lib/core/storage/media_cache.dart), [avatar_photo.dart](../../apps/mobile/lib/core/design/components/avatar_photo.dart), [clear_player_photos_on_sign_out.dart](../../apps/mobile/lib/core/storage/clear_player_photos_on_sign_out.dart).
**Watch out:** a widget test cannot decode an image inside the fake clock; use `tester.runAsync` ([sample_photo.dart](../../apps/mobile/test/helpers/sample_photo.dart)).
**Check yourself:** a club changes its crest but keeps the same URL. When does the phone show the new one?

<details><summary>Answer</summary>After the cached copy passes the lifetime the server sent; stalePeriod does not decide it.</details>
