# App Links (verified deep links)
> An `https` link that Android opens straight in our app, because our website says the app may handle it.

**Problem:** a custom scheme (`thegame://room/K7M2QX`) is often not tappable in WhatsApp or X, any app can claim it, and it shows nothing when the app is missing. A plain `https` link opens the browser.

**How:**
- The app declares an `intent-filter` with `android:autoVerify="true"` for `https://<host>/r/*`.
- The host serves `/.well-known/assetlinks.json` with our app id and the SHA-256 of the key that signed the build. Android downloads it at install time; if it matches, the link opens the app with no chooser.
- Without the app, the same link opens the site's fallback page (the room code and a copy button), so one link works for everyone.
- In Flutter, go_router receives the path `/r/K7M2QX`; the router hands the code to `RoomLinkViewModel`, which joins after sign-in.

**In our code:** the filter in [AndroidManifest.xml](../../apps/mobile/android/app/src/main/AndroidManifest.xml), the host in [build.gradle.kts](../../apps/mobile/android/app/build.gradle.kts), the site in [apps/links-site/](../../apps/links-site/), the code reader `findRoomCodeInLink` in [room_link.dart](../../apps/mobile/lib/features/battles/lobby/domain/models/room_link.dart), tests in [room_link_test.dart](../../apps/mobile/test/features/battles/lobby/room_link_test.dart).

**Watch out:**
- The fingerprint is per signing key: debug keys differ per laptop and CI, and the Play Store re-signs releases with its own key (copy that SHA-256 from the Play Console).
- Check verification on a device: `adb shell pm get-app-links com.example.thegame.dev` must say `verified`.

**Check yourself:** why does the link carry only the room code, and no user id or token?
<details><summary>Answer</summary>Links get forwarded, screenshotted and indexed. The code is already what a friend would type; anything more would let a stranger act as the sender. Joining still goes through the normal join with its block check and rate limit.</details>
