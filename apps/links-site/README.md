# Room links site

Static files for room links `https://<links host>/r/<code>` (`docs/architecture/03-workflows.md` §3.6, ADR-0029). During development the host is GitHub Pages of the organization: `https://the-game22027.github.io`.

| File | Why |
|---|---|
| `.well-known/assetlinks.json` | Android App Links: Android opens `/r/*` in the app without asking. One entry per app id and signing key |
| `404.html` | GitHub Pages has no routing, so every `/r/<code>` lands here: the code, a copy button, and on Android an "open in the app" intent for in-app browsers that ignore App Links |
| `index.html` | Placeholder home page |
| `.nojekyll` | Without it GitHub Pages hides folders starting with a dot, so `.well-known` would not be served |

## Publish

GitHub Pages serves an organization site only from a **public** repository named `the-game22027.github.io`, and the monorepo is private. So this folder is copied there:

```bash
git clone git@github.com:the-game22027/the-game22027.github.io.git /tmp/links-site
rsync -a --delete --exclude .git --exclude README.md apps/links-site/ /tmp/links-site/
git -C /tmp/links-site add -A && git -C /tmp/links-site commit -m "update room links site" && git -C /tmp/links-site push
```

Then check `https://the-game22027.github.io/.well-known/assetlinks.json` returns the JSON, and Android's verification: `adb shell pm get-app-links com.example.thegame.dev` (the host should be `verified`).

## Signing keys

The fingerprint in `assetlinks.json` is the **debug key of one development machine** (`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`). A build signed with another key (another laptop, CI) still opens the links through the chooser, not straight into the app. Add each key's SHA-256 to the list; add the release key and the prod app id when DEC-52 picks the real id.

iOS universal links need `apple-app-site-association` with the Apple developer team id: added when the Apple account exists.
